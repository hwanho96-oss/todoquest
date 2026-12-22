import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/analytics/analytics_events.dart';
import 'package:todoquest/analytics/analytics_service.dart';
import 'package:todoquest/app.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/models/task_tag.dart';
import 'package:todoquest/state/app_state.dart';

import 'test_helpers.dart';

/// Records every call so tests can assert names and parameters.
class _RecordingAnalytics extends AnalyticsService {
  final List<(String, Map<String, Object>)> events = [];
  final List<String> screens = [];

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {
    events.add((name, params));
  }

  @override
  void logScreenView(String screenName) => screens.add(screenName);

  List<(String, Map<String, Object>)> named(String name) =>
      events.where((e) => e.$1 == name).toList();
}

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

/// Sunday, 2026-12-06 10:00.
final _today = DateTime(2026, 12, 6, 10);

const _titleWords = [
  'Gym',
  'squat',
  'row',
  'Hydration',
  'Water',
  'secret memo',
];

Future<AppState> _initState(
  _FixedClock clock,
  _RecordingAnalytics analytics,
) async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState(dayClock: clock, analytics: analytics);
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FixedClock clock;
  late _RecordingAnalytics analytics;

  setUp(() {
    clock = _FixedClock(_today);
    analytics = _RecordingAnalytics();
  });

  test('task_created sends counts and flags, never the title', () async {
    final state = await _initState(clock, analytics);
    state.addTask(
      TaskDraft(
        title: 'Gym',
        checklist: const ['squat', 'row'],
        date: DateTime(2026, 12, 6),
        time: const TimeOfDay(hour: 7, minute: 30),
        repeatKind: TaskRepeatKind.weekly,
        weekDays: const [2, 4],
        tag: TaskTag.exercise,
      ),
    );

    final created = analytics.named(AnalyticsEvents.taskCreated);
    expect(created, hasLength(1));
    expect(created.single.$2, {
      AnalyticsParams.repeatKind: 'weekly',
      AnalyticsParams.weekDayCount: 2,
      AnalyticsParams.hasTime: 1,
      AnalyticsParams.checklistCount: 2,
      AnalyticsParams.hasTag: 1,
    });
  });

  test('task_completed fires on every completion, not on undo', () async {
    final state = await _initState(clock, analytics);
    state.addTask(
      TaskDraft(
        title: 'Gym',
        checklist: const [],
        date: DateTime(2026, 12, 6),
        repeatKind: TaskRepeatKind.daily,
      ),
    );
    final gym = state.incompleteTasks.singleWhere((t) => t.title == 'Gym');

    await state.toggleTaskCompleted(gym.id);
    final completed = analytics.named(AnalyticsEvents.taskCompleted);
    expect(completed, hasLength(1));
    expect(completed.single.$2, {AnalyticsParams.repeatKind: 'daily'});

    await state.toggleTaskCompleted(gym.id); // undo
    expect(analytics.named(AnalyticsEvents.taskCompleted), hasLength(1));
  });

  test('first_task_completed fires once, even after undo', () async {
    final state = await _initState(clock, analytics);
    state.addTask(
      TaskDraft(
        title: 'Second',
        checklist: const [],
        date: DateTime(2026, 12, 6),
        repeatKind: TaskRepeatKind.none,
      ),
    );
    final first = state.incompleteTasks.first;
    final second = state.incompleteTasks[1];

    expect(analytics.named(AnalyticsEvents.firstTaskCompleted), isEmpty);
    await state.toggleTaskCompleted(first.id);
    expect(analytics.named(AnalyticsEvents.firstTaskCompleted), hasLength(1));

    await state.toggleTaskCompleted(first.id); // undo keeps the flag
    await state.toggleTaskCompleted(second.id);
    expect(analytics.named(AnalyticsEvents.firstTaskCompleted), hasLength(1));
    expect(state.hasCompletedFirstTask, isTrue);
  });

  test('bundle_created sends kind and item count only', () async {
    final state = await _initState(clock, analytics);
    state.addBundle(
      GoalBundle(
        id: 'bundle_1',
        name: 'Hydration',
        kind: GoalKind.amount,
        items: const [
          GoalItem(
            id: 'i0',
            name: 'Water',
            period: GoalPeriod.week,
            target: 700,
            unit: 'ml',
            step: 100,
          ),
          GoalItem(
            id: 'i1',
            name: 'Tea',
            period: GoalPeriod.month,
            target: 10,
            unit: 'cups',
            step: 1,
          ),
        ],
        createdAt: _today,
      ),
    );

    final created = analytics.named(AnalyticsEvents.bundleCreated);
    expect(created, hasLength(1));
    expect(created.single.$2, {
      AnalyticsParams.goalKind: 'amount',
      AnalyticsParams.itemCount: 2,
    });
  });

  test(
    'goal_record_added reports plus, minus and timer; no-op skipped',
    () async {
      final state = await _initState(clock, analytics);
      const water = GoalItem(
        id: 'water',
        name: 'Water',
        period: GoalPeriod.week,
        target: 700,
        unit: 'ml',
        step: 100,
      );
      const reading = GoalItem(
        id: 'reading',
        name: 'Reading',
        period: GoalPeriod.week,
        target: 120,
        unit: '',
        step: 10,
      );

      state.addGoalRecord(water, _today, 100);
      state.addGoalRecord(water, _today, -100);
      state.addGoalRecord(water, _today, -100); // already 0: nothing changes
      state.startGoalTimer(reading.id);
      clock.fixed = _today.add(const Duration(minutes: 3));
      state.stopGoalTimer(reading);

      final records = analytics.named(AnalyticsEvents.goalRecordAdded);
      expect(records.map((e) => e.$2), [
        {AnalyticsParams.goalKind: 'amount', AnalyticsParams.direction: 'plus'},
        {
          AnalyticsParams.goalKind: 'amount',
          AnalyticsParams.direction: 'minus',
        },
        {AnalyticsParams.goalKind: 'time', AnalyticsParams.direction: 'timer'},
      ]);
    },
  );

  test('no event carries user-written text', () async {
    final state = await _initState(clock, analytics);
    state.addTask(
      TaskDraft(
        title: 'Gym',
        checklist: const ['squat', 'row'],
        date: DateTime(2026, 12, 6),
        repeatKind: TaskRepeatKind.weekly,
        weekDays: const [2],
      ),
    );
    state.addBundle(
      GoalBundle(
        id: 'b',
        name: 'Hydration',
        kind: GoalKind.time,
        items: const [
          GoalItem(
            id: 'i',
            name: 'Water',
            period: GoalPeriod.week,
            target: 60,
            unit: '',
            step: 10,
          ),
        ],
        createdAt: _today,
      ),
    );

    for (final (_, params) in analytics.events) {
      for (final value in params.values) {
        if (value is String) {
          expect(_titleWords, isNot(contains(value)));
        } else {
          expect(value, isA<int>());
        }
      }
    }
  });

  testWidgets('tab taps send screen_view with the tab name', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = await _initState(clock, analytics);
    await tester.pumpWidget(TodoquestApp(appState: state));
    await pumpFrames(tester);

    await tester.tap(find.byTooltip('Calendar'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('Home'));
    await pumpFrames(tester);

    expect(analytics.screens, ['stats', 'home']);
  });
}
