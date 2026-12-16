import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/models/task_tag.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/state/storage_keys.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

/// Tuesday, 2026-12-08 10:00.
final _tuesday = DateTime(2026, 12, 8, 10);

const _item = GoalItem(
  id: 'item_water',
  name: 'Water',
  period: GoalPeriod.week,
  target: 700,
  unit: 'ml',
  step: 100,
);

Future<AppState> _reload(DateTime now) async {
  final state = AppState(dayClock: _FixedClock(now));
  await state.init();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'tasks, bundles, records and first-completion survive a reload',
    () async {
      final first = await _reload(_tuesday);
      expect(first.hasCompletedFirstTask, isFalse);

      first.addTask(
        TaskDraft(
          title: 'Gym',
          checklist: const ['squat', 'row'],
          date: DateTime(2026, 12, 8),
          time: const TimeOfDay(hour: 7, minute: 30),
          repeatKind: TaskRepeatKind.weekly,
          weekDays: const [2, 4],
          tag: TaskTag.exercise,
        ),
      );
      final gym = first.incompleteTasks.singleWhere((t) => t.title == 'Gym');
      await first.toggleTaskCompleted(gym.id);
      await first.toggleTaskCompleted(gym.id);
      await first.toggleTaskCompleted(gym.id);

      first.addBundle(
        GoalBundle(
          id: 'bundle_1',
          name: 'Hydration',
          kind: GoalKind.amount,
          tagId: TaskTag.health.id,
          items: const [_item],
          createdAt: DateTime(2026, 12, 1, 9),
        ),
      );
      first.addGoalRecord(_item, DateTime(2026, 12, 7), 300);

      final second = await _reload(_tuesday);
      final restored = second.tasks.singleWhere((t) => t.title == 'Gym');
      expect(restored.id, gym.id);
      expect(restored.repeatKind, TaskRepeatKind.weekly);
      expect(restored.weekDays, [2, 4]);
      expect(restored.checklist, ['squat', 'row']);
      expect(restored.tagId, TaskTag.exercise.id);
      expect(restored.hasTime, isTrue);
      expect(restored.scheduledTime, DateTime(2026, 12, 8, 7, 30));
      expect(restored.date, DateTime(2026, 12, 8));
      expect(restored.isCompleted, isTrue, reason: 'same day stays done');
      expect(restored.goldAwarded, isTrue);
      expect(second.hasCompletedFirstTask, isTrue);

      final bundle = second.bundles.single;
      expect(bundle.name, 'Hydration');
      expect(bundle.kind, GoalKind.amount);
      expect(bundle.tagId, TaskTag.health.id);
      expect(bundle.createdAt, DateTime(2026, 12, 1, 9));
      expect(bundle.items.single.unit, 'ml');
      expect(second.recordedOn(_item.id, DateTime(2026, 12, 7)), 300);

      final thursday = await _reload(DateTime(2026, 12, 10, 10));
      final next = thursday.tasks.singleWhere((t) => t.title == 'Gym');
      expect(next.isCompleted, isFalse, reason: 'new day resets repeats');
      expect(thursday.hasCompletedFirstTask, isTrue);
    },
  );

  test('samples seed only when no task list was ever saved', () async {
    final fresh = await _reload(_tuesday);
    expect(fresh.tasks, isNotEmpty);

    SharedPreferences.setMockInitialValues({StorageKeys.tasks: '[]'});
    final emptied = await _reload(_tuesday);
    expect(emptied.tasks, isEmpty);
  });

  test('broken JSON loads as empty lists without crashing', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.tasks: '{not json',
      StorageKeys.bundles: '[{"id": 1}]',
      StorageKeys.goalRecords: '[1, 2]',
      StorageKeys.lastRolloverDay: 'yesterday',
    });
    final state = await _reload(_tuesday);
    expect(state.tasks, isEmpty);
    expect(state.bundles, isEmpty);
    expect(state.recordedOn(_item.id, DateTime(2026, 12, 7)), 0);
    expect(state.hasCompletedFirstTask, isFalse);
  });
}
