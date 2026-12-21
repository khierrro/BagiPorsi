import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerohunger/data/claim_store.dart';
import 'package:zerohunger/data/food_catalog.dart';
import 'package:zerohunger/data/food_info.dart';
import 'package:zerohunger/data/store_hours.dart';
import 'package:zerohunger/data/user_profile_store.dart';
import 'package:zerohunger/main.dart';
import 'package:zerohunger/screens/checkout_makanan.dart';
import 'package:zerohunger/screens/klaim_saya.dart';
import 'package:zerohunger/screens/profil_pages.dart';
import 'package:zerohunger/widgets/food_info_card.dart';

void main() {
  void useSize(WidgetTester tester, Size size, [double scale = 1]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final width in [320.0, 360.0, 390.0, 430.0]) {
    testWidgets('Dampak Baikmu tampil utuh pada lebar $width', (tester) async {
      useSize(tester, Size(width, 844));
      final store = ClaimStore();
      addTearDown(store.dispose);
      await tester.pumpWidget(MaterialApp(home: DampakBaikPage(store: store)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.textContaining('Estimasi dihitung dari'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  }

  test('Jam buka toko menentukan jadwal pengambilan', () {
    StoreHours.enforced = true;
    addTearDown(() => StoreHours.enforced = false);
    final hours = StoreHours.of('Toko Roti Prima');
    DateTime at(int day, int h, [int m = 0]) => DateTime(2027, 1, day, h, m);
    expect(hours.label, '06.00-21.00');
    expect(hours.isOpenAt(at(28, 6)), isTrue);
    expect(hours.isOpenAt(at(28, 20, 59)), isTrue);
    expect(hours.isOpenAt(at(28, 21)), isFalse);
    expect(hours.nextOpening(at(28, 2)), at(28, 6));
    expect(hours.nextOpening(at(28, 22)), at(29, 6));
    expect(hours.nextOpening(at(28, 10)), at(28, 10));
  });

  testWidgets('Checkout menolak jadwal di luar jam buka', (tester) async {
    StoreHours.enforced = true;
    addTearDown(() => StoreHours.enforced = false);
    final store = ClaimStore();
    final profile = UserProfileStore();
    addTearDown(store.dispose);
    addTearDown(profile.dispose);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    DateTime at(int h) =>
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day, h);
    Future<VoidCallback?> confirmAt(int hour) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CheckoutMakanan(
            key: ValueKey(hour),
            food: foodCatalog.first,
            quantity: 1,
            claims: store,
            profile: profile,
            pickupAt: at(hour),
            safeUntil: at(23),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Konfirmasi klaim'),
          )
          .onPressed;
    }

    expect(await confirmAt(22), isNull);
    expect(find.textContaining('Toko tutup pada jam itu'), findsOneWidget);
    expect(await confirmAt(10), isNotNull);
    expect(find.textContaining('Toko buka 06.00-21.00'), findsOneWidget);
  });

  test('Semua makanan katalog punya info bahan', () {
    for (final food in foodCatalog) {
      expect(FoodInfo.of(food.foodName).allergens, isNotNull);
    }
    expect(FoodInfo.of('Makanan Tak Dikenal').halal, isNull);
  });

  testWidgets('Info bahan ditandai data contoh dan muat di teks 200%', (
    tester,
  ) async {
    useSize(tester, const Size(320, 640), 2);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FoodInfoCard(foodName: 'Roti Gandum & Croissant'),
          ),
        ),
      ),
    );
    expect(find.textContaining('Data contoh'), findsOneWidget);
    expect(find.text('Mengandung Gluten'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Laporan hanya untuk klaim yang sudah diambil, sekali saja', () async {
    final store = ClaimStore();
    addTearDown(store.dispose);
    final claim = await store.create(foodCatalog.first, 1);
    expect(() => store.report(claim.code, 'Lainnya'), throwsStateError);
    await store.collect(claim.code);
    expect(() => store.report(claim.code, ' '), throwsStateError);
    await store.report(claim.code, 'Lainnya', note: ' keras ');
    expect(() => store.report(claim.code, 'Lainnya'), throwsStateError);
    final restored = FoodClaim.fromJson(store.history.single.toJson());
    expect(restored.reportReason, 'Lainnya');
    expect(restored.reportNote, 'keras');
    expect(restored.isReported, isTrue);
    expect(restored.status, ClaimStatus.collected);
  });

  testWidgets('Laporkan masalah dari riwayat pada 320 dp, teks 200%', (
    tester,
  ) async {
    useSize(tester, const Size(320, 640), 2);
    final store = ClaimStore();
    addTearDown(store.dispose);
    final claim = await store.create(foodCatalog.first, 1);
    await store.collect(claim.code);
    await tester.pumpWidget(MaterialApp(home: KlaimSaya(store: store)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Riwayat (').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Riwayat (').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Laporkan masalah').hitTestable(),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laporkan masalah'));
    await tester.pumpAndSettle();
    final reason = find.text('Kemasan rusak atau tidak higienis');
    await tester.ensureVisible(reason);
    await tester.pumpAndSettle();
    await tester.tap(reason);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kirim laporan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim laporan'));
    await tester.pumpAndSettle();
    expect(store.history.single.reportReason, contains('Kemasan rusak'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Urutan Segera dikonsumsi dan Paling segar', (tester) async {
    useSize(tester, const Size(430, 1600));
    // Hentikan animasi dekorasi Beranda yang berputar terus.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const BagiPorsiApp());
    await tester.pumpAndSettle();
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    Future<void> sort(String from, String to) async {
      await tester.tap(find.textContaining(from).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(to).last);
      await tester.pumpAndSettle();
    }

    await sort('Urutkan', 'Segera dikonsumsi');
    expect(y('Paket Buah Campur'), lessThan(y('Paket Sayuran Segar')));
    await sort('Segera dikonsumsi', 'Paling segar');
    expect(y('Paket Sayuran Segar'), lessThan(y('Paket Buah Campur')));
  });
}
