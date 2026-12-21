import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerohunger/data/claim_store.dart';
import 'package:zerohunger/data/food_catalog.dart';
import 'package:zerohunger/data/food_freshness.dart';
import 'package:zerohunger/screens/cek_kelayakan.dart';
import 'package:zerohunger/widgets/freshness_widgets.dart';

void main() {
  final ref = DateTime(2027, 1, 28, 11, 17);

  test('Format tanggal dan jam dinamis', () {
    expect(FoodFreshness.clock(ref), '28/01/2027, 11.17');
    expect(
      FoodFreshness.clock(DateTime(2026, 12, 4, 9, 5)),
      '04/12/2026, 09.05',
    );
  });

  test('Batas konsumsi mengikuti tanggal akses', () {
    final buah = FoodFreshness.of('Paket Buah Campur');
    final sayur = FoodFreshness.of('Paket Sayuran Segar');
    // Buah potong lewat batas aman beberapa jam lagi di hari yang sama.
    expect(buah.safeUntil(ref), DateTime(2027, 1, 28, 13, 47));
    // Sayuran masih aman 3 hari ke depan.
    expect(sayur.safeUntil(ref), DateTime(2027, 1, 31, 11, 17));
  });

  test('Persentase kelayakan dihitung pada waktu pengambilan', () {
    final nasi = FoodFreshness.of('Nasi Uduk Komplit');
    final cooked = nasi.cookedAt(ref);
    // Baru dimasak 100%, turun hingga 0% pada batas aman (6 jam).
    expect(nasi.percentAt(cooked, cooked: cooked), 100);
    expect(
      nasi.percentAt(cooked.add(const Duration(hours: 3)), cooked: cooked),
      50,
    );
    expect(
      nasi.levelAtTime(cooked.add(const Duration(hours: 1)), cooked: cooked),
      FreshnessLevel.segar,
    );
    expect(
      nasi.levelAtTime(cooked.add(const Duration(hours: 3)), cooked: cooked),
      FreshnessLevel.baik,
    );
    expect(
      nasi.levelAtTime(cooked.add(const Duration(hours: 5)), cooked: cooked),
      FreshnessLevel.cukup,
    );
    final late = cooked.add(const Duration(hours: 7));
    expect(nasi.percentAt(late, cooked: cooked), 0);
    expect(nasi.levelAtTime(late, cooked: cooked), FreshnessLevel.tidakLayak);
    expect(nasi.leftLabelAt(late, cooked: cooked), 'Lewat 1 jam');
  });

  test(
    'Klaim menyimpan jadwal pengambilan dan menolak jadwal tidak valid',
    () async {
      final store = ClaimStore();
      addTearDown(store.dispose);
      final now = DateTime.now();
      final safeUntil = now.add(const Duration(hours: 3));
      final pickup = now.add(const Duration(hours: 1));
      final claim = await store.create(
        foodCatalog.first,
        1,
        pickupAt: pickup,
        safeUntil: safeUntil,
      );
      expect(claim.pickupAt, pickup);
      expect(claim.safeUntil, safeUntil);
      expect(claim.expiresAt, pickup.add(FoodClaim.pickupGrace));
      expect(
        () => store.create(
          foodCatalog.first,
          1,
          pickupAt: safeUntil.add(const Duration(minutes: 5)),
          safeUntil: safeUntil,
        ),
        throwsStateError,
      );
      expect(
        () => store.create(
          foodCatalog.first,
          1,
          pickupAt: now.subtract(const Duration(hours: 1)),
        ),
        throwsStateError,
      );
    },
  );

  test('Food waste dikurangi dihitung dari porsi yang sudah diambil', () async {
    final store = ClaimStore();
    addTearDown(store.dispose);
    final claim = await store.create(foodCatalog.first, 2);
    expect(store.wasteSavedKg, 0);
    await store.collect(claim.code);
    expect(store.rescuedPortions, 2);
    expect(store.wasteSavedKg, closeTo(0.8, 0.0001));
    expect(store.wasteSavedLabel, '0,8 kg');
    expect(store.co2SavedLabel, '2,0 kg');
  });

  testWidgets('Panel kelayakan mengikuti jam pengambilan dan hanya penunjuk', (
    tester,
  ) async {
    Widget panel(DateTime at) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: FreshnessPanel(foodName: 'Paket Buah Campur', evaluateAt: at),
        ),
      ),
    );
    await tester.pumpWidget(panel(DateTime.now()));
    expect(find.text('Level keamanan: Cukup'), findsOneWidget);
    // Hanya penunjuk: bar statis, tanpa slider yang bisa digeser.
    expect(find.byType(Slider), findsNothing);
    expect(find.byKey(const ValueKey('freshness-bar')), findsOneWidget);
    // Makanan di Detail sudah diperiksa pemiliknya: tanpa panduan & scan.
    expect(find.text('Panduan cek'), findsNothing);
    expect(find.text('Scan foto'), findsNothing);

    await tester.pumpWidget(
      panel(DateTime.now().add(const Duration(hours: 6))),
    );
    expect(find.text('Level keamanan: Tidak layak'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('Scan menilai makanan pada jadwal pengambilan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ScanKelayakanPage(foodName: 'Nasi Uduk Komplit')),
    );
    await tester.tap(find.text('Mulai pindai'));
    // Frame pertama memulai animasi pindai; baru kemudian waktu dimajukan.
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Masih dalam jadwal konsumsi'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: ScanKelayakanPage(
          key: const ValueKey('terlambat'),
          foodName: 'Nasi Uduk Komplit',
          evaluateAt: DateTime.now().add(const Duration(hours: 12)),
        ),
      ),
    );
    await tester.tap(find.text('Mulai pindai'));
    // Frame pertama memulai animasi pindai; baru kemudian waktu dimajukan.
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    // Layak sekarang, tetapi jadwal melewati batas aman: hasil mengikuti 0%.
    expect(find.text('Tidak layak pada jadwal ini'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
