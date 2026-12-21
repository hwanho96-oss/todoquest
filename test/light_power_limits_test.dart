import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/app_rules.dart';
import 'package:todoquest/core/date_key.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

final _today = DateTime(2026, 12, 6, 10);

GoalBundle _bundle(int i) => GoalBundle(
  id: 'bundle_$i',
  name: 'Bundle $i',
  kind: GoalKind.amount,
  items: const [
    GoalItem(
      id: 'item_0',
      name: 'Water',
      period: GoalPeriod.week,
      target: 700,
      unit: 'ml',
      step: 100,
    ),
  ],
  createdAt: DateTime(2026, 12, 6),
);

void _add(AppState state, String title, {TaskRepeatKind kind = TaskRepeatKind.none}) {
  state.addTask(
    TaskDraft(
      title: title,
      checklist: const [],
      date: DateTime(2026, 12, 6),
      repeatKind: kind,
    ),
  );
}

Map<String, dynamic> _storedTask({required int goldReward}) => {
  'id': 'old_1',
  'title': 'Old',
  'scheduledTime': DateTime(2026, 12, 6, 9).toIso8601String(),
  'hasTime': true,
  'date': '2026-12-06',
  'repeatKind': 'none',
  'weekDays': <int>[],
  'checklist': <String>[],
  'isCompleted': false,
  'goldAwarded': false,
  'goldReward': goldReward,
};

Future<AppState> _loaded(_FixedClock clock) async {
  final state = AppState(dayClock: clock);
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FixedClock clock;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = _FixedClock(_today);
  });

  test('new and sample tasks store a reward of 5, 10, 15 or 20', () async {
    final state = await _loaded(clock);
    for (final task in state.tasks) {
      expect(AppRules.taskRewardOptions, contains(task.goldReward));
    }
    for (var i = 0; i < 8; i++) {
      _add(state, 'Task $i');
    }
    for (final task in state.tasks) {
      expect(AppRules.taskRewardOptions, contains(task.goldReward));
    }
  });

  test('previously stored goldReward of 10 stays 10', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: jsonEncode([_storedTask(goldReward: 10)]),
    });
    final state = await _loaded(clock);
    expect(state.tasks.single.goldReward, 10);
  });

  test('unchecking and checking again does not award twice', () async {
    final state = await _loaded(clock);
    _add(state, 'Once');
    final task = state.tasks.singleWhere((t) => t.title == 'Once');
    final reward = task.goldReward;

    await state.toggleTaskCompleted(task.id);
    final afterFirst = state.gold;
    expect(afterFirst, reward);
    expect(task.goldAwarded, isTrue);

    await state.toggleTaskCompleted(task.id);
    await state.toggleTaskCompleted(task.id);
    expect(state.gold, afterFirst);
    expect(task.goldReward, reward);
  });

  test('repeating task rerolls its stored reward on a new day', () async {
    final state = await _loaded(clock);
    _add(state, 'Daily', kind: TaskRepeatKind.daily);
    final daily = state.tasks.singleWhere((t) => t.title == 'Daily');
    await state.toggleTaskCompleted(daily.id);
    expect(daily.goldAwarded, isTrue);

    clock.fixed = DateTime(2026, 12, 7, 10);
    final next = state.tasks.singleWhere((t) => t.title == 'Daily');
    expect(next.goldAwarded, isFalse);
    expect(AppRules.taskRewardOptions, contains(next.goldReward));
  });

  test('daily light power never exceeds 200 and cap notice follows pending', () async {
    final state = await _loaded(clock);
    await state.awardGold(190);
    expect(state.lightPowerEarnedToday, 190);
    await state.awardGold(50);
    expect(state.lightPowerEarnedToday, AppRules.dailyGoldCap);
    expect(state.gold, AppRules.dailyGoldCap);
    expect(state.isLightCapReached, isTrue);

    clock.fixed = DateTime(2026, 12, 7, 10);
    expect(state.lightPowerEarnedToday, 0);
  });

  test('pending rewards on today list can reach the daily cap', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: jsonEncode([
        for (var i = 0; i < 10; i++)
          {..._storedTask(goldReward: 20), 'id': 'p_$i', 'title': 'P$i'},
      ]),
    });
    final state = await _loaded(clock);
    expect(state.unawardedLightPowerToday, 200);
    expect(state.lightPowerEarnedToday, 0);
    expect(state.isLightCapReached, isTrue);
  });

  test('earned day from yesterday counts as 0 today', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.goldEarnedToday: 200,
      StorageKeys.goldEarnedDay: dateKey(DateTime(2026, 12, 5)),
      StorageKeys.tasks: jsonEncode(<Object>[]),
    });
    final state = await _loaded(clock);
    expect(state.lightPowerEarnedToday, 0);
    expect(state.isLightCapReached, isFalse);
  });

  test('free plan stops at 10 tasks and premium lifts the limit', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: jsonEncode(<Object>[]),
    });
    final state = await _loaded(clock);
    for (var i = 0; i < 12; i++) {
      _add(state, 'Free $i');
    }
    expect(state.tasks, hasLength(AppRules.freeTaskLimit));
    expect(state.hasReachedFreeTaskLimit, isTrue);

    await state.setPremium(true);
    expect(state.isPremium, isTrue);
    _add(state, 'Premium extra');
    expect(state.tasks, hasLength(AppRules.freeTaskLimit + 1));

    final restored = await _loaded(clock);
    expect(restored.isPremium, isTrue);
  });

  test('free plan stops at 3 bundles and premium lifts the limit', () async {
    final state = await _loaded(clock);
    for (var i = 0; i < 5; i++) {
      state.addBundle(_bundle(i));
    }
    expect(state.bundles, hasLength(AppRules.freeBundleLimit));
    expect(state.hasReachedFreeBundleLimit, isTrue);

    await state.setPremium(true);
    state.addBundle(_bundle(9));
    expect(state.bundles, hasLength(AppRules.freeBundleLimit + 1));
  });
}
