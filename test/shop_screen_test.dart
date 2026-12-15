import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/theme/app_colors.dart';
import 'package:todoquest/widgets/shop/shop_category_tabs.dart';
import 'package:todoquest/widgets/shop/shop_item_card.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('character tab shows shop layout shell', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Character'));
    await pumpFrames(tester);

    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Bottoms'), findsOneWidget);
    expect(find.text('Weapons'), findsOneWidget);
    expect(find.text('Backgrounds'), findsOneWidget);
    expect(find.text('Gold'), findsNothing);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppColors.shopBackground,
      ),
      findsWidgets,
    );

    expect(find.byType(ShopCategoryTabs), findsOneWidget);
    await tester.tap(find.text('Weapons'));
    await pumpFrames(tester);
    expect(find.text('Weapons'), findsOneWidget);
  });

  testWidgets('item card opens detail popup with Buy and closes on X',
      (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Character'));
    await pumpFrames(tester);

    await tester.tap(find.byType(ShopItemCard).first);
    await pumpFrames(tester);

    expect(find.text('Buy'), findsOneWidget);
    expect(find.text('Item details'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester);

    expect(find.text('Buy'), findsNothing);
    expect(find.text('Item details'), findsNothing);
  });
}
