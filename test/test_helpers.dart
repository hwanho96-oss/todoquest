import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/widgets/character/layered_character.dart';
import 'package:todoquest/widgets/my_home/my_home_furniture_view.dart';

Future<void> tapWeaponRack(WidgetTester tester) async {
  await tester.tap(
    find.byWidgetPredicate(
      (w) => w is MyHomeFurnitureView && w.furniture.id == 'weapon_rack',
    ),
  );
  await pumpFrames(tester);
}

Future<void> openWardrobe(WidgetTester tester) async {
  await tester.tap(find.byTooltip('My Home'));
  await pumpFrames(tester);
  await tester.tap(
    find.byWidgetPredicate(
      (widget) =>
          widget is MyHomeFurnitureView && widget.furniture.id == 'wardrobe',
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await pumpFrames(tester);
}

Future<AppState> pumpShopApp(
  WidgetTester tester, {
  Future<void> Function(AppState state)? beforePump,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final appState = AppState();
  await appState.init();
  await beforePump?.call(appState);
  await tester.pumpWidget(TodoquestApp(appState: appState));
  await pumpFrames(tester);
  return appState;
}

List<String> characterLayerPaths(WidgetTester tester) {
  final layered = tester.widget<LayeredCharacter>(
    find.byType(LayeredCharacter),
  );
  return [for (final layer in layered.layers) layer.assetPath];
}

/// Home loops clouds / island bob forever, so `pumpAndSettle` never returns.
/// Advances frames for [duration] instead.
Future<void> pumpFrames(
  WidgetTester tester, {
  Duration duration = const Duration(seconds: 1),
}) async {
  const step = Duration(milliseconds: 50);
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    await tester.pump(step);
    elapsed += step;
  }
}
