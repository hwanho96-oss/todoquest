import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/l10n/app_localizations.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';
import 'package:todoquest/theme/app_durations.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/swipe_delete_item.dart';
import 'package:todoquest/widgets/task_pages/analysis_page.dart';
import 'package:todoquest/widgets/task_pages/expanded_tasks_body.dart';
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
  bool analysis = false,
  bool expanded = false,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final state = await _state();
  state.addBundle(_health());
  state.addBundle(_study());
  await tester.pumpWidget(TodoquestApp(appState: state));
  await pumpFrames(tester);

  if (analysis) {
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await pumpFrames(tester);
    expect(find.byType(AnalysisPage), findsOneWidget);
  }
  if (expanded) {
    state.requestTaskOverview();
    await pumpFrames(
      tester,
      duration:
          AppDurations.homeSheetExpandDuration +
          const Duration(milliseconds: 300),
    );
    expect(state.homeTasksExpanded, isTrue);
  }
  return state;
}

Finder _bundleRow(String name) {
  return find.descendant(
    of: find.descendant(
      of: find.byType(ExpandedTasksBody),
      matching: find.byType(SwipeDeleteItem),
    ),
    matching: find.text(name),
  );
}

Future<void> _showBundleRow(WidgetTester tester, String name) async {
  final list = find.descendant(
    of: find.byType(ExpandedTasksBody),
    matching: find.byType(ListView),
  );
  await tester.scrollUntilVisible(
    _bundleRow(name),
    200,
    scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
  );
  await pumpFrames(tester, duration: const Duration(milliseconds: 300));
}

Future<void> _moveBySteps(
  TestGesture gesture,
  WidgetTester tester,
  Offset offset, {
  int steps = 10,
}) async {
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(offset / steps.toDouble());
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _finishAnimations(WidgetTester tester) async {
  await pumpFrames(
    tester,
    duration:
        AppDurations.swipeDeleteRemoveDuration +
        AppDurations.swipeDeleteSnapBackDuration +
        const Duration(milliseconds: 300),
  );
}

double _cardWidth(WidgetTester tester) {
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  return width * AppSpacing.cardWidthFactor;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('edit sheet swipe deletes a bundle and its records', (
    tester,
  ) async {
    final state = await _pumpApp(tester, expanded: true);
    state.addGoalRecord(_water, _day, 100);
    state.addGoalRecord(_read, _day, 5, kind: GoalKind.time);
    state.startGoalTimer(_read.id);
    final gold = state.gold;
    await tester.pump();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ExpandedTasksBody)),
    );
    await _showBundleRow(tester, 'Study');
    expect(find.text(l10n.homeBundleSection), findsOneWidget);
    expect(find.text(l10n.statsItemCount(1)), findsWidgets);

    final distance =
        _cardWidth(tester) * (AppSpacing.swipeDeleteThresholdRatio + 0.1);
    await tester.drag(_bundleRow('Study'), Offset(-distance, 0));
    await _finishAnimations(tester);

    expect(state.bundles.any((b) => b.id == 'bundle_study'), isFalse);
    expect(state.bundles.any((b) => b.id == 'bundle_health'), isTrue);
    expect(state.recordedOn(_read.id, _day), 0);
    expect(state.goalTimerStartedAt(_read.id), isNull);
    expect(state.recordedOn(_water.id, _day), 100);
    expect(state.gold, gold);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(StorageKeys.goalRecords),
      isNot(contains('item_read')),
    );
    expect(
      prefs.getString(StorageKeys.bundles),
      isNot(contains('bundle_study')),
    );

    final reloaded = await _state();
    expect(reloaded.bundles.any((b) => b.id == 'bundle_study'), isFalse);
    expect(reloaded.recordedOn(_read.id, _day), 0);
    expect(reloaded.recordedOn(_water.id, _day), 100);
    expect(reloaded.gold, gold);
  });

  testWidgets('short bundle swipe and swipe returned below threshold keep it', (
    tester,
  ) async {
    final state = await _pumpApp(tester, expanded: true);
    await _showBundleRow(tester, 'Health');
    final width = _cardWidth(tester);

    await tester.drag(
      _bundleRow('Health'),
      Offset(-width * (AppSpacing.swipeDeleteThresholdRatio * 0.4), 0),
    );
    await _finishAnimations(tester);
    expect(state.bundles.any((b) => b.id == 'bundle_health'), isTrue);

    final gesture = await tester.startGesture(
      tester.getCenter(_bundleRow('Health')),
    );
    final armedDistance = width * (AppSpacing.swipeDeleteThresholdRatio + 0.15);
    await _moveBySteps(gesture, tester, Offset(-armedDistance, 0));
    await _moveBySteps(gesture, tester, Offset(armedDistance * 0.8, 0));
    await gesture.up();
    await _finishAnimations(tester);

    expect(state.bundles.any((b) => b.id == 'bundle_health'), isTrue);
    final reloaded = await _state();
    expect(reloaded.bundles.any((b) => b.id == 'bundle_health'), isTrue);
  });

  testWidgets('collapsed analysis page does not delete on a left swipe', (
    tester,
  ) async {
    final state = await _pumpApp(tester, analysis: true);
    expect(state.homeTasksExpanded, isFalse);
    expect(
      find.descendant(
        of: find.byType(AnalysisPage),
        matching: find.byType(SwipeDeleteItem),
      ),
      findsNothing,
    );

    final card = find.descendant(
      of: find.byType(HomeGoalCard),
      matching: find.textContaining('Water'),
    );
    await tester.drag(
      card.first,
      Offset(-_cardWidth(tester) * AppSpacing.swipeDeleteMaxRatio, 0),
    );
    await _finishAnimations(tester);

    expect(state.bundles.any((b) => b.id == 'bundle_health'), isTrue);
    expect(state.bundles.any((b) => b.id == 'bundle_study'), isTrue);
  });

  test('deleteGoalBundle ignores an unknown id', () async {
    final state = await _state();
    state.addBundle(_health());
    state.addGoalRecord(_water, _day, 100);

    await state.deleteGoalBundle('missing');
    await state.deleteBundle('missing');

    expect(state.bundles.single.id, 'bundle_health');
    expect(state.recordedOn(_water.id, _day), 100);
  });
}
