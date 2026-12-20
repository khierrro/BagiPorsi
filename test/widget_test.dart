import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zerohunger/main.dart';
import 'package:zerohunger/screens/pilih_restoran.dart';
import 'package:zerohunger/screens/listing_makanan.dart';
import 'package:zerohunger/screens/peta.dart';
import 'package:zerohunger/screens/profil.dart';

void main() {
  setUp(() {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  });

  for (final size in const [Size(320, 640), Size(390, 844), Size(430, 932)]) {
    testWidgets('Navigasi dan scan dapat dijangkau pada $size, teks 200%', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const BagiPorsiApp());
      await tester.pumpAndSettle();
      for (final label in ['Peta', 'Klaim', 'Chat', 'Profil']) {
        final tab = find.text(label).hitTestable();
        expect(tab, findsOneWidget);
        await tester.tap(tab);
        await tester.pumpAndSettle();
      }
      final scan = find.text('Scan kelayakan makanan');
      await tester.scrollUntilVisible(
        scan.hitTestable(),
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(scan);
      await tester.pumpAndSettle();
      for (final label in [
        'Ambil foto',
        'Unggah dari galeri',
        'Buka panduan cek kelayakan',
      ]) {
        final button = find.text(label);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
      }
      await tester.tap(find.text('Buka panduan cek kelayakan'));
      await tester.pumpAndSettle();
      expect(find.text('Panduan Cek Kelayakan'), findsOneWidget);
    });
  }

  testWidgets('Beranda tampil saat aplikasi dibuka', (tester) async {
    await tester.pumpWidget(const BagiPorsiApp());
    await tester.pumpAndSettle();

    expect(find.byType(ListingMakanan), findsOneWidget);
    expect(find.text('Selamatkan porsi, jaga bumi kita.'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    // Widget tests return HTTP 400, exercising the offline image fallback.
    expect(find.byIcon(Icons.broken_image_outlined), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Navigasi membuka halaman yang dipilih', (tester) async {
    await tester.pumpWidget(const BagiPorsiApp());

    await tester.tap(find.text('Peta'));
    await tester.pumpAndSettle();
    expect(find.byType(Peta), findsOneWidget);
    expect(find.text('Peta Restoran'), findsNothing);
    expect(find.text('AREA PENCARIAN'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.byType(PilihRestoran), findsOneWidget);
    expect(find.text('Pesan'), findsOneWidget);
    expect(find.text('Pilih restoran'), findsOneWidget);
    expect(find.text('Ketik pesan...'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byType(Profil), findsOneWidget);
    expect(find.text('Profil Saya'), findsNothing);
    expect(find.text('Pejuang Pangan'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.byType(ListingMakanan), findsOneWidget);
  });
}
