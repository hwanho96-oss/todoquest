import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/theme/app_colors.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/character/layered_character.dart';
import 'package:todoquest/widgets/my_home/my_home_carry_sway.dart';
import 'package:todoquest/widgets/shop/shop_category_tabs.dart';
import 'package:todoquest/widgets/my_home/my_home_furniture_view.dart';
import 'package:todoquest/widgets/shop/shop_item_card.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('my home wardrobe drawer shows shop layout', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await _openWardrobe(tester);

    expect(find.text('Wardrobe'), findsWidgets);
    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Bottoms'), findsOneWidget);
    expect(find.text('Weapons'), findsOneWidget);
    expect(find.text('Backgrounds'), findsNothing);
    expect(find.text('Gold'), findsNothing);
    expect(find.byType(ShopItemCard), findsNWidgets(3));

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                AppColors.myHomeDrawer,
      ),
      findsWidgets,
    );

    expect(find.byType(ShopCategoryTabs), findsOneWidget);
    await tester.tap(find.text('Weapons'));
    await pumpFrames(tester);
    expect(find.text('Weapons'), findsOneWidget);
  });

  testWidgets('moved wardrobe still opens the wardrobe drawer when tapped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await appState.moveFurniture('wardrobe', 0.55, 0.78);
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('My Home'));
    await pumpFrames(tester);

    final wardrobe = find.byWidgetPredicate(
      (widget) =>
          widget is MyHomeFurnitureView &&
          widget.furniture.id == 'wardrobe' &&
          (widget.furniture.u - 0.55).abs() < 0.0001 &&
          (widget.furniture.v - 0.78).abs() < 0.0001,
    );
    expect(wardrobe, findsOneWidget);
    expect(find.text('Tops'), findsNothing);

    await tester.tap(wardrobe);
    await tester.pump();
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isTrue);
    expect(find.text('Tops'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await pumpFrames(tester);

    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Bottoms'), findsOneWidget);
    expect(find.byType(ShopCategoryTabs), findsOneWidget);
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isTrue);
  });

  testWidgets('item card opens detail popup with Buy and closes on X', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await _openWardrobe(tester);

    await tester.tap(find.byType(ShopItemCard).first);
    await pumpFrames(tester);

    expect(find.text('Buy'), findsOneWidget);
    expect(find.text('Item details'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester);

    expect(find.text('Buy'), findsNothing);
    expect(find.text('Item details'), findsNothing);
  });

  testWidgets('buying and equipping a sword does not throw', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await appState.awardGold(200);
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await _openWardrobe(tester);

    expect(_layerPaths(tester), [
      ArtAssets.heroMaleIdlePath,
      ArtAssets.heroWeaponSwordPath,
      ArtAssets.heroFistSwordMalePath,
    ]);
    expect(find.byType(MyHomeGroundShadow), findsOneWidget);

    await tester.tap(find.text('Weapons'));
    await pumpFrames(tester);
    await tester.tap(find.byType(ShopItemCard).first);
    await pumpFrames(tester);
    expect(find.text('Wooden Sword'), findsWidgets);

    await tester.tap(find.text('Buy'));
    await pumpFrames(tester);
    await tester.tap(find.text('Equip'));
    await pumpFrames(tester);

    expect(_layerPaths(tester), [
      ArtAssets.heroMaleIdlePath,
      ArtAssets.heroWeaponSwordPath,
      ArtAssets.heroFistSwordMalePath,
    ]);
    expect(find.byType(MyHomeGroundShadow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openWardrobe(WidgetTester tester) async {
  await tester.tap(find.byTooltip('My Home'));
  await pumpFrames(tester);
  await tester.tap(find.byTooltip('Decorate'));
  await pumpFrames(tester);
  await tester.tap(find.text('Wardrobe').first);
  await pumpFrames(tester);
}

List<String> _layerPaths(WidgetTester tester) {
  final layered = tester.widget<LayeredCharacter>(
    find.byType(LayeredCharacter),
  );
  return [for (final layer in layered.layers) layer.assetPath];
}
