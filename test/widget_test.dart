import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zerohunger/main.dart';
import 'package:zerohunger/data/claim_store.dart';
import 'package:zerohunger/data/food_catalog.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:zerohunger/screens/pilih_restoran.dart';
import 'package:zerohunger/screens/listing_makanan.dart';
import 'package:zerohunger/screens/peta.dart';
import 'package:zerohunger/screens/profil.dart';
import 'package:zerohunger/screens/profil_pages.dart';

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

  test('Foto katalog disertakan dalam bundle offline', () async {
    for (final item in foodCatalog) {
      expect(item.imageUrl, startsWith('assets/foods/'));
      final bytes = await rootBundle.load(item.imageUrl);
      expect(bytes.lengthInBytes, greaterThan(1000));
    }
  });

  testWidgets('Surplus terdekat berubah ketika stok habis', (tester) async {
    final store = ClaimStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(BagiPorsiApp(claims: store));
    await tester.pumpAndSettle();
    expect(find.text('Paket Buah Campur · Gratis'), findsOneWidget);
    await store.create(foodCatalog.last, foodCatalog.last.portionsLeft);
    await tester.pumpAndSettle();
    expect(find.text('Paket Buah Campur · Gratis'), findsNothing);
    expect(find.text('Nasi Uduk Komplit · Rp 10.000'), findsOneWidget);
    expect(find.text('3 pilihan makanan tersedia'), findsOneWidget);
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan Kelayakan Makanan'), findsOneWidget);
  });

  testWidgets('Peta bisa berganti tampilan tanpa kehilangan filter', (
    tester,
  ) async {
    await tester.pumpWidget(const BagiPorsiApp());
    await tester.tap(find.text('Peta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Gratis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat peta'));
    await tester.pumpAndSettle();
    expect(find.text('2 pilihan untuk diselamatkan'), findsOneWidget);
  });

  for (final page in ['poin', 'dampak']) {
    testWidgets('Riwayat $page dan lencana pada 320 dp, font 200%', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = ClaimStore();
      addTearDown(store.dispose);
      for (final food in foodCatalog) {
        final c = await store.create(food, food.portionsLeft);
        await store.collect(c.code);
      }
      await tester.pumpWidget(
        MaterialApp(
          home: page == 'poin'
              ? PoinKamuPage(store: store)
              : DampakBaikPage(store: store),
        ),
      );
      await tester.pumpAndSettle();
      if (page == 'poin') expect(find.text('Sepuluh porsi'), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -390));
        await tester.pumpAndSettle();
      }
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
    final photos = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => i.image);
    expect(photos.whereType<NetworkImage>(), isEmpty);
    expect(
      photos.whereType<AssetImage>().any(
        (a) => a.assetName.startsWith('assets/foods/'),
      ),
      isTrue,
    );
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
