import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerohunger/data/chat_store.dart';
import 'package:zerohunger/data/claim_store.dart';
import 'package:zerohunger/data/food_catalog.dart';
import 'package:zerohunger/data/food_info.dart';
import 'package:zerohunger/screens/chat_penjual.dart';
import 'package:zerohunger/screens/detail_makanan.dart';
import 'package:zerohunger/widgets/claim_scope.dart';
import 'package:zerohunger/widgets/food_info_card.dart';

void main() {
  for (final name in [...foodCatalog.map((f) => f.foodName), 'Menu baru']) {
    testWidgets('Hasil scan toko hanya dibaca dan muat di teks 200%: $name', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  StoreScanCard(foodName: name),
                  FoodInfoCard(foodName: name),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        find.text(
          FoodInfo.of(name).scanNote ?? 'Hasil scan belum tersedia dari toko.',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((w) => w is ButtonStyleButton),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Detail memuat hasil scan toko tanpa tombol scan', (
    tester,
  ) async {
    final food = foodCatalog.first;
    await tester.pumpWidget(
      MaterialApp(
        home: DetailMakanan(
          merchantName: food.merchantName,
          foodName: food.foodName,
          distance: food.distance,
          portionsLeft: food.portionsLeft,
          originalPrice: food.originalPrice,
          discountPrice: food.discountPrice,
          imageUrl: food.imageUrl,
          isFree: food.isFree,
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.byType(StoreScanCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hasil scan foto dari toko'), findsOneWidget);
    expect(find.text('Scan makanan'), findsNothing);
  });

  testWidgets('Sisa porsi di Chat berkurang setelah klaim', (tester) async {
    final store = ClaimStore();
    final chat = ChatStore();
    addTearDown(store.dispose);
    final food = foodCatalog.first;
    await tester.pumpWidget(
      ClaimScope(
        store: store,
        chatStore: chat,
        child: MaterialApp(
          home: ChatPenjual(restaurant: food, store: chat),
        ),
      ),
    );
    expect(
      find.textContaining('Sisa ${food.portionsLeft} porsi'),
      findsOneWidget,
    );
    await store.create(food, 1);
    await tester.pump();
    expect(
      find.textContaining('Sisa ${food.portionsLeft - 1} porsi'),
      findsOneWidget,
    );
  });
}
