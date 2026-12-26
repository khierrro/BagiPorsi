import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zerohunger/data/photo_check.dart';
import 'package:zerohunger/screens/cek_kelayakan.dart';

/// Piksel RGBA berwarna sama sebanyak [count].
Uint8List _solid(int r, int g, int b, {int count = 100}) => Uint8List.fromList([
  for (var i = 0; i < count; i++) ...[r, g, b, 255],
]);

/// Gabungan dua warna: [ratio] bagian berwarna kedua.
Uint8List _mix(List<int> base, List<int> spot, double ratio) {
  const count = 200;
  final spots = (count * ratio).round();
  return Uint8List.fromList([
    for (var i = 0; i < count; i++) ...[...(i < spots ? spot : base), 255],
  ]);
}

/// Membuat foto PNG berwarna polos untuk simulasi unggahan.
Future<Uint8List> _png(Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 40, 30), Paint()..color = color);
  for (var x = 0.0; x < 40; x += 8) {
    canvas.drawRect(
      Rect.fromLTWH(x, 0, 4, 30),
      Paint()..color = const Color(0x55000000),
    );
  }
  final image = await recorder.endRecording().toImage(40, 30);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  group('Analisis warna foto', () {
    test('Bidang polos ditandai sebagai foto minim detail', () {
      expect(PhotoCheck.fromRgba(_solid(180, 120, 70)).lowDetail, isTrue);
    });
    test('Roti kecokelatan merata dinilai normal', () {
      final check = PhotoCheck.fromRgba(_solid(196, 140, 82));
      expect(check.unclear, isFalse);
      expect(check.darkSpots, PhotoLevel.ok);
      expect(check.mold, PhotoLevel.ok);
      expect(check.penalty, 0);
    });

    test('Foto terlalu gelap diminta diulang', () {
      final check = PhotoCheck.fromRgba(_solid(20, 18, 15));
      expect(check.tooDark, isTrue);
      expect(check.unclear, isTrue);
    });

    test('Warna hijau-keabuan kusam terdeteksi sebagai jamur', () {
      final check = PhotoCheck.fromRgba(
        _mix([196, 140, 82], [120, 140, 115], 0.3),
      );
      expect(check.mold, PhotoLevel.bad);
    });

    test('Sayuran hijau segar tidak dianggap jamur', () {
      final check = PhotoCheck.fromRgba(_solid(60, 170, 50));
      expect(check.mold, PhotoLevel.ok);
    });

    test('Bercak gelap menurunkan penilaian warna', () {
      final check = PhotoCheck.fromRgba(
        _mix([210, 170, 120], [40, 30, 25], 0.25),
      );
      expect(check.darkSpots, PhotoLevel.warn);
      expect(check.penalty, greaterThan(0));
    });
  });

  for (final source in [ImageSource.camera, ImageSource.gallery]) {
    final camera = source == ImageSource.camera;
    final action = camera ? 'Ambil foto' : 'Unggah dari galeri';
    final failure = camera
        ? 'Kamera tidak bisa dibuka.'
        : 'Galeri tidak bisa dibuka.';
    testWidgets('$action bisa dicoba lagi setelah izin ditolak dan batal', (
      tester,
    ) async {
      final requests = <ImageSource>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ScanKelayakanPage(
            pickPhoto: (selected) async {
              requests.add(selected);
              if (requests.length == 1) {
                throw PlatformException(code: 'access_denied');
              }
              return null;
            },
          ),
        ),
      );
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.text(failure), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(requests, [source, source]);
      expect(find.text(failure), findsNothing);
      expect(find.text('Hapus foto'), findsNothing);
      final scan = find.widgetWithText(FilledButton, 'Mulai pindai');
      expect(tester.widget<FilledButton>(scan).onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Foto dari galeri dipakai untuk pemindaian', (tester) async {
    final bytes = await tester.runAsync(() => _png(const Color(0xFFC48C52)));
    ImageSource? asked;
    await tester.pumpWidget(
      MaterialApp(
        home: ScanKelayakanPage(
          pickPhoto: (source) async {
            asked = source;
            return bytes;
          },
        ),
      ),
    );

    // Label batasan pemeriksaan langsung terlihat sejak halaman dibuka.
    expect(find.text('Perkiraan dari warna foto'), findsOneWidget);

    // Dari Profil (tanpa nama makanan) pindai menunggu foto diunggah.
    final scan = find.widgetWithText(FilledButton, 'Mulai pindai');
    expect(tester.widget<FilledButton>(scan).onPressed, isNull);

    await tester.tap(find.text('Unggah dari galeri'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(asked, ImageSource.gallery);
    expect(find.text('Foto kamu siap dipindai.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.widget<FilledButton>(scan).onPressed, isNotNull);

    await tester.tap(scan);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Tidak ada indikasi visual mencurigakan'), findsOneWidget);
    expect(find.text('Pencahayaan foto'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hapus foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus foto'));
    await tester.pump();
    expect(tester.widget<FilledButton>(scan).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Foto gelap ditolak dengan saran mengambil ulang', (
    tester,
  ) async {
    final bytes = await tester.runAsync(() => _png(const Color(0xFF141210)));
    await tester.pumpWidget(
      MaterialApp(
        home: ScanKelayakanPage(
          foodName: 'Nasi Uduk Komplit',
          pickPhoto: (_) async => bytes,
        ),
      ),
    );
    await tester.tap(find.text('Ambil foto'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.tap(find.text('Mulai pindai'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Foto kurang jelas'), findsOneWidget);
    expect(find.text('Terlalu gelap'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
