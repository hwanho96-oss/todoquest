import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('stats tab selects a bundle and records progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();
    const item = GoalItem(
      id: 'item_0',
      name: 'Reading',
      period: GoalPeriod.week,
      target: 30,
      unit: '',
      step: 10,
    );
    appState.addBundle(
      GoalBundle(
        id: 'bundle_0',
        name: 'Study',
        kind: GoalKind.time,
        items: const [item],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    await tester.pumpWidget(TodoquestApp(appState: appState));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Stats'));
    await pumpFrames(tester);
    expect(find.text("Choose one from 'Choose bundle' above"), findsOneWidget);

    await tester.tap(find.text('Choose bundle'));
    await pumpFrames(tester);
    await tester.tap(find.text('Study'));
    await pumpFrames(tester);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('0 / 30 min'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Increase'));
      await tester.pump();
    }
    expect(find.text('30 / 30 min'), findsOneWidget);
    expect(find.text('Achieved!'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(appState.goalTimerStartedAt(item.id), isNotNull);
    expect(find.textContaining('Stop'), findsOneWidget);
    await tester.tap(find.textContaining('Stop'));
    await tester.pump();
    expect(appState.goalTimerStartedAt(item.id), isNull);
    expect(tester.takeException(), isNull);
  });
}
