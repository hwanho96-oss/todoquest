import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/app_rules.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/widgets/create/form_primary_button.dart';

import 'test_helpers.dart';

GoalItem _item({
  String name = 'Drink water',
  int target = 700,
  String unit = 'ml',
  int step = 100,
}) => GoalItem(
  id: 'item_0',
  name: name,
  period: GoalPeriod.week,
  target: target,
  unit: unit,
  step: step,
);

GoalBundle _bundle({
  String name = 'Health',
  GoalKind kind = GoalKind.amount,
  List<GoalItem>? items,
}) => GoalBundle(
  id: 'bundle_0',
  name: name,
  kind: kind,
  items: items ?? [_item()],
  createdAt: DateTime(2026, 12, 6),
);

void main() {
  group('GoalBundle.isValid', () {
    test('valid bundle passes', () {
      expect(_bundle().isValid, isTrue);
    });

    test('empty bundle name fails', () {
      expect(_bundle(name: '  ').isValid, isFalse);
    });

    test('empty item name fails', () {
      expect(_bundle(items: [_item(name: ' ')]).isValid, isFalse);
    });

    test('no items fails', () {
      expect(_bundle(items: []).isValid, isFalse);
    });

    test('too many items fails', () {
      final items = List.generate(AppRules.maxBundleItems + 1, (_) => _item());
      expect(_bundle(items: items).isValid, isFalse);
    });

    test('zero target fails', () {
      expect(_bundle(items: [_item(target: 0)]).isValid, isFalse);
    });

    test('zero step fails', () {
      expect(_bundle(items: [_item(step: 0)]).isValid, isFalse);
    });

    test('amount kind with empty unit fails', () {
      expect(_bundle(items: [_item(unit: '')]).isValid, isFalse);
    });

    test('time kind passes without unit', () {
      final bundle = _bundle(
        kind: GoalKind.time,
        items: [_item(unit: '')],
      );
      expect(bundle.isValid, isTrue);
    });
  });

  testWidgets('bundle form adds items and saves a bundle', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Create quest'));
    await pumpFrames(tester);
    await tester.tap(find.text('Create a goal bundle'));
    await pumpFrames(tester);

    Finder field(String hint) => find.widgetWithText(TextField, hint);
    bool submitEnabled() =>
        tester
            .widget<FormPrimaryButton>(find.byType(FormPrimaryButton))
            .onPressed !=
        null;

    await tester.enterText(field('e.g. Study'), 'Health');
    await tester.enterText(field('e.g. Drink water'), 'Water');
    await tester.enterText(field('e.g. 700'), '700');
    await tester.enterText(field('e.g. 100'), '100');
    await tester.pump();
    expect(submitEnabled(), isFalse);
    await tester.enterText(field('e.g. ml'), 'ml');
    await tester.pump();
    expect(submitEnabled(), isTrue);

    await tester.ensureVisible(find.text('Add item'));
    await tester.tap(find.text('Add item'));
    await pumpFrames(tester);
    expect(find.text('Item 2'), findsOneWidget);
    expect(submitEnabled(), isFalse);
    await tester.tap(find.byTooltip('Remove item').last);
    await pumpFrames(tester);
    expect(find.text('Item 2'), findsNothing);
    expect(find.byTooltip('Remove item'), findsNothing);

    await tester.ensureVisible(find.text('Time'));
    await tester.tap(find.text('Time'));
    await tester.pump();
    expect(field('e.g. ml'), findsNothing);
    expect(find.text('min'), findsNWidgets(2));

    await tester.tap(find.text('Create'));
    await pumpFrames(tester);
    expect(find.text('New goal bundle'), findsNothing);
    final saved = appState.bundles.single;
    expect(saved.kind, GoalKind.time);
    expect(saved.items.single.unit, '');
    expect(saved.items.single.target, 700);
  });

  test('addBundle appends to bundles and notifies', () {
    final state = AppState();
    var notified = 0;
    state.addListener(() => notified++);

    final bundle = _bundle();
    state.addBundle(bundle);

    expect(state.bundles, [bundle]);
    expect(notified, 1);
    expect(() => state.bundles.add(bundle), throwsUnsupportedError);
  });
}
