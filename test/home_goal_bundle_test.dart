import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/theme/app_durations.dart';
import 'package:todoquest/widgets/stats/goal_timer_button.dart';
import 'package:todoquest/widgets/task_pages/analysis_page.dart';
import 'package:todoquest/widgets/task_pages/home_goal_card.dart';

import 'test_helpers.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}

final _day = DateTime(2026, 12, 8, 10);

const _water = GoalItem(
  id: 'item_water',
  name: 'Water',
  period: GoalPeriod.week,
  target: 700,
  unit: 'ml',
  step: 100,
);

const _read = GoalItem(
  id: 'item_read',
  name: 'Reading',
  period: GoalPeriod.month,
  target: 60,
  unit: '',
  step: 5,
);

GoalBundle _health() => GoalBundle(
  id: 'bundle_health',
  name: 'Health',
  kind: GoalKind.amount,
  items: const [_water],
  createdAt: DateTime(2026, 12, 6),
);

GoalBundle _study() => GoalBundle(
  id: 'bundle_study',
  name: 'Study',
  kind: GoalKind.time,
  items: const [_read],
  createdAt: DateTime(2026, 12, 6),
);

Future<AppState> _state() async {
  final state = AppState(dayClock: _FixedClock(_day));
  await state.init();
  return state;
}

Future<AppState> _pumpApp(
  WidgetTester tester, {
  bool bundles = true,
  bool analysis = false,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final state = await _state();
  if (bundles) {
    state.addBundle(_health());
    state.addBundle(_study());
  }
  await tester.pumpWidget(TodoquestApp(appState: state));
  await pumpFrames(tester);

  if (analysis) {
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await pumpFrames(tester);
    expect(find.byType(AnalysisPage), findsOneWidget);
  }
  return state;
}

Finder _analysisCard(String itemName) {
  return find.descendant(
    of: find.byType(HomeGoalCard),
    matching: find.textContaining(itemName),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('analysis page shows goal cards and + / - change today', (
    tester,
  ) async {
    final state = await _pumpApp(tester, analysis: true);
    final l10n = AppLocalizations.of(tester.element(find.byType(AnalysisPage)));

    expect(find.byType(HomeGoalCard), findsWidgets);
    expect(_analysisCard('Water'), findsOneWidget);
    expect(find.textContaining('Health'), findsWidgets);
    expect(find.textContaining('0 / 700 ml'), findsOneWidget);
    expect(find.textContaining(l10n.statsThisWeek), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.a11yIncrease).hitTestable());
    await tester.pump();
    expect(state.recordedOn(_water.id, _day), 100);
    expect(find.textContaining('100 / 700 ml'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.a11yDecrease).hitTestable());
    await tester.pump();
    expect(state.recordedOn(_water.id, _day), 0);

    final decrease = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byType(HomeGoalCard),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.label == l10n.a11yDecrease,
            ),
          )
          .hitTestable(),
    );
    expect(decrease.properties.enabled, isFalse);
  });

  testWidgets('analysis cards follow bundle order and time cards show timer', (
    tester,
  ) async {
    await _pumpApp(tester, analysis: true);
    final l10n = AppLocalizations.of(tester.element(find.byType(AnalysisPage)));
    final list = find.descendant(
      of: find.byType(AnalysisPage),
      matching: find.byType(Scrollable),
    );

    await tester.drag(list, const Offset(0, -200));
    await pumpFrames(tester);

    expect(_analysisCard('Reading').hitTestable(), findsOneWidget);
    expect(find.textContaining(l10n.statsThisMonth), findsOneWidget);
    expect(
      find
          .descendant(
            of: find.byType(HomeGoalCard),
            matching: find.byType(GoalTimerButton),
          )
          .hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('analysis page shows the empty notice without bundles', (
    tester,
  ) async {
    await _pumpApp(tester, bundles: false, analysis: true);
    final l10n = AppLocalizations.of(tester.element(find.byType(AnalysisPage)));
    expect(find.text(l10n.statsNoBundles), findsOneWidget);
    expect(find.byType(HomeGoalCard), findsNothing);
  });

  testWidgets('pulling down on the analysis page opens the edit sheet', (
    tester,
  ) async {
    final state = await _pumpApp(tester, analysis: true);
    expect(state.homeTasksExpanded, isFalse);

    await tester.drag(_analysisCard('Water').first, const Offset(0, 300));
    await pumpFrames(
      tester,
      duration:
          AppDurations.pullToExpandSpinDuration +
          AppDurations.homeSheetExpandDuration +
          const Duration(milliseconds: 500),
    );

    expect(state.homeTasksExpanded, isTrue);
  });

  testWidgets('pulling down on the empty analysis page opens the edit sheet', (
    tester,
  ) async {
    final state = await _pumpApp(tester, bundles: false, analysis: true);
    final l10n = AppLocalizations.of(tester.element(find.byType(AnalysisPage)));

    await tester.drag(find.text(l10n.statsNoBundles), const Offset(0, 300));
    await pumpFrames(
      tester,
      duration:
          AppDurations.pullToExpandSpinDuration +
          AppDurations.homeSheetExpandDuration +
          const Duration(milliseconds: 500),
    );

    expect(state.homeTasksExpanded, isTrue);
  });
}
