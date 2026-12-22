import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/widgets/create/form_round_icon_button.dart';
import 'package:todoquest/widgets/stats/goal_performance_gauge.dart';
import 'package:todoquest/widgets/stats/goal_timer_button.dart';

import 'test_helpers.dart';

class _FixedClock extends DayClock {
  const _FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}

const _reading = GoalItem(
  id: 'item_0',
  name: 'Reading',
  period: GoalPeriod.week,
  target: 30,
  unit: '',
  step: 10,
);

const _water = GoalItem(
  id: 'item_1',
  name: 'Water',
  period: GoalPeriod.month,
  target: 700,
  unit: 'ml',
  step: 100,
);

Future<AppState> _pumpStats(WidgetTester tester, {bool bundles = true}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final appState = AppState(dayClock: _FixedClock(DateTime(2026, 12, 8, 10)));
  await appState.init();
  if (bundles) {
    appState.addBundle(
      GoalBundle(
        id: 'bundle_0',
        name: 'Study',
        kind: GoalKind.time,
        items: const [_reading],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    appState.addBundle(
      GoalBundle(
        id: 'bundle_1',
        name: 'Health',
        kind: GoalKind.amount,
        items: const [_water],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    appState.addGoalRecord(
      _reading,
      DateTime(2026, 12, 8),
      30,
      kind: GoalKind.time,
    );
    appState.addGoalRecord(_water, DateTime(2026, 12, 8), 100);
    appState.addGoalRecord(_water, DateTime(2026, 12, 1), 200);
  }
  await tester.pumpWidget(TodoquestApp(appState: appState));
  await pumpFrames(tester);

  await tester.tap(find.byTooltip('Calendar'));
  await pumpFrames(tester);
  return appState;
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await pumpFrames(tester, duration: const Duration(milliseconds: 200));
}

void main() {
  testWidgets('stats tab filters weekly and monthly gauges by item period', (
    tester,
  ) async {
    await _pumpStats(tester);

    expect(find.text('Choose bundle'), findsNothing);
    expect(find.text('Weekly results'), findsOneWidget);
    expect(find.text('Monthly results'), findsOneWidget);
    expect(find.text('Tap weekly or monthly results'), findsWidgets);
    expect(find.byType(GoalPerformanceGauge), findsNothing);

    await tester.tap(find.text('Weekly results'));
    await pumpFrames(tester);

    await _reveal(tester, find.text('Reading'));
    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('30 / 30 min'), findsOneWidget);
    expect(find.text('Achieved!'), findsOneWidget);
    expect(find.text('Health'), findsNothing);
    expect(find.text('Water'), findsNothing);
    expect(find.byType(FormRoundIconButton), findsNothing);
    expect(find.byType(GoalTimerButton), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Monthly results'),
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Monthly results'));
    await pumpFrames(tester);

    await _reveal(tester, find.text('300 / 700 ml'));
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('300 / 700 ml'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
    expect(find.text('Reading'), findsNothing);
    expect(find.text('30 / 150 min'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stats tab shows period empty messages when items do not match', (
    tester,
  ) async {
    final appState = await _pumpStats(tester, bundles: false);
    appState.addBundle(
      GoalBundle(
        id: 'bundle_1',
        name: 'Health',
        kind: GoalKind.amount,
        items: const [_water],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    await pumpFrames(tester);

    await tester.tap(find.text('Weekly results'));
    await pumpFrames(tester);
    await _reveal(tester, find.text('There are no weekly goal items.'));
    expect(find.text('There are no weekly goal items.'), findsOneWidget);
    expect(find.text('Health'), findsNothing);
    expect(find.text('Water'), findsNothing);

    appState.addBundle(
      GoalBundle(
        id: 'bundle_0',
        name: 'Study',
        kind: GoalKind.time,
        items: const [_reading],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    await pumpFrames(tester);
    await _reveal(tester, find.text('Reading'));
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('There are no weekly goal items.'), findsNothing);
  });

  testWidgets('monthly results shows an empty message without monthly items', (
    tester,
  ) async {
    final appState = await _pumpStats(tester, bundles: false);
    appState.addBundle(
      GoalBundle(
        id: 'bundle_0',
        name: 'Study',
        kind: GoalKind.time,
        items: const [_reading],
        createdAt: DateTime(2026, 12, 6),
      ),
    );
    await pumpFrames(tester);

    await tester.tap(find.text('Monthly results'));
    await pumpFrames(tester);
    await _reveal(tester, find.text('There are no monthly goal items.'));
    expect(find.text('There are no monthly goal items.'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
    expect(find.text('Reading'), findsNothing);
    expect(find.byType(GoalPerformanceGauge), findsNothing);
  });

  testWidgets('chosen performance period survives switching tabs', (
    tester,
  ) async {
    await _pumpStats(tester);
    await tester.tap(find.text('Weekly results'));
    await pumpFrames(tester);
    await _reveal(tester, find.text('Reading'));
    expect(find.text('Reading'), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Calendar'));
    await pumpFrames(tester);

    await _reveal(tester, find.text('Reading'));
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('30 / 30 min'), findsOneWidget);
  });

  testWidgets('stats tab shows the empty message without bundles', (
    tester,
  ) async {
    await _pumpStats(tester, bundles: false);
    await tester.tap(find.text('Weekly results'));
    await pumpFrames(tester);

    await _reveal(
      tester,
      find.text('Goal bundles you create with + will show up here'),
    );
    expect(
      find.text('Goal bundles you create with + will show up here'),
      findsOneWidget,
    );
    expect(find.byType(GoalPerformanceGauge), findsNothing);
  });
}
