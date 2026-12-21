import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/core/task_recurrence.dart';
import 'package:todoquest/models/task_draft.dart';
import 'package:todoquest/models/task_repeat.dart';
import 'package:todoquest/state/app_state.dart';

class _FixedClock extends DayClock {
  _FixedClock(this.fixed);

  DateTime fixed;

  @override
  DateTime now() => fixed;
}

/// Sunday, 2026-12-06 10:00.
final _today = DateTime(2026, 12, 6, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FixedClock clock;
  late AppState state;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = _FixedClock(_today);
    state = AppState(dayClock: clock);
  });

  void add(
    String title,
    DateTime date, {
    TaskRepeatKind kind = TaskRepeatKind.none,
    TimeOfDay? time,
    List<String> checklist = const [],
    List<int> weekDays = const [],
  }) {
    state.addTask(
      TaskDraft(
        title: title,
        checklist: checklist,
        date: date,
        time: time,
        repeatKind: kind,
        weekDays: weekDays,
      ),
    );
  }

  bool visibleOn(String title, DateTime day) {
    clock.fixed = DateTime(day.year, day.month, day.day, 10);
    return state.incompleteTasks.any((t) => t.title == title);
  }

  test('(a) today / none is listed', () {
    add('A', DateTime(2026, 12, 6));
    final added = state.incompleteTasks.where((t) => t.title == 'A').single;
    expect(added.id, startsWith('task_'));
    expect([5, 10, 15, 20], contains(added.goldReward));
    expect(added.memo, isNull);
  });

  test('(b) tomorrow / none is not listed today', () {
    add('B', DateTime(2026, 12, 7));
    expect(visibleOn('B', DateTime(2026, 12, 6)), isFalse);
    expect(visibleOn('B', DateTime(2026, 12, 7)), isTrue);
  });

  test('(c) daily starting yesterday shows today', () {
    add('C', DateTime(2026, 12, 5), kind: TaskRepeatKind.daily);
    expect(visibleOn('C', DateTime(2026, 12, 6)), isTrue);
  });

  test('(d) weekly from Thursday: next Thursday yes, Friday no', () {
    add('D', DateTime(2026, 12, 3), kind: TaskRepeatKind.weekly);
    expect(visibleOn('D', DateTime(2026, 12, 10)), isTrue);
    expect(visibleOn('D', DateTime(2026, 12, 4)), isFalse);
  });

  test('weekly Tue/Thu/Sat from Tue 12/1', () {
    add(
      'W',
      DateTime(2026, 12, 1),
      kind: TaskRepeatKind.weekly,
      weekDays: [6, 2, 4, 4],
    );
    expect(visibleOn('W', DateTime(2026, 12, 3)), isTrue);
    expect(visibleOn('W', DateTime(2026, 12, 4)), isFalse);
    expect(visibleOn('W', DateTime(2026, 12, 5)), isTrue);
    expect(visibleOn('W', DateTime(2026, 12, 8)), isTrue);
    expect(visibleOn('W', DateTime(2026, 11, 28)), isFalse);
  });

  test('weekly Tue only from Thu 12/3 starts on the next Tuesday', () {
    add('T', DateTime(2026, 12, 3), kind: TaskRepeatKind.weekly, weekDays: [2]);
    expect(visibleOn('T', DateTime(2026, 12, 3)), isFalse);
    expect(visibleOn('T', DateTime(2026, 12, 8)), isTrue);
  });

  test('(e) monthly from 12/6: 1/6 yes, 1/7 no', () {
    add('E', DateTime(2026, 12, 6), kind: TaskRepeatKind.monthly);
    expect(visibleOn('E', DateTime(2027, 1, 6)), isTrue);
    expect(visibleOn('E', DateTime(2027, 1, 7)), isFalse);
  });

  test('(f) yearly from 2025-12-06: 2026-12-06 yes, 12-07 no', () {
    add('F', DateTime(2025, 12, 6), kind: TaskRepeatKind.yearly);
    expect(visibleOn('F', DateTime(2026, 12, 6)), isTrue);
    expect(visibleOn('F', DateTime(2026, 12, 7)), isFalse);
  });

  test('(g) nothing before the start date', () {
    for (final kind in TaskRepeatKind.values) {
      expect(
        occursOn(kind, DateTime(2026, 12, 10), DateTime(2026, 12, 6), clock),
        isFalse,
        reason: kind.name,
      );
    }
  });

  test('(h) no-time sorts last; checklist joins into memo', () {
    add('NoTime', DateTime(2026, 12, 6), checklist: ['a', 'b']);
    add(
      'Timed',
      DateTime(2026, 12, 6),
      time: const TimeOfDay(hour: 23, minute: 0),
    );
    final sorted = state.routineTasksNearestFirst();
    expect(sorted.last.title, 'NoTime');
    expect(sorted.last.hasTime, isFalse);
    expect(sorted.last.scheduledTime, DateTime(2026, 12, 6));
    expect(sorted.last.memo, 'a, b');
    expect(sorted.any((t) => t.title == 'Timed'), isTrue);
    expect(sorted.map((t) => t.id).toSet().length, sorted.length);
  });

  test('monthly 31st and yearly Feb 29 skip missing days (rrule default)', () {
    bool on(TaskRepeatKind k, DateTime s, DateTime d) =>
        occursOn(k, s, d, clock);
    final jan31 = DateTime(2027, 1, 31);
    expect(on(TaskRepeatKind.monthly, jan31, DateTime(2027, 2, 28)), isFalse);
    expect(on(TaskRepeatKind.monthly, jan31, DateTime(2027, 3, 31)), isTrue);
    final leap = DateTime(2028, 2, 29);
    expect(on(TaskRepeatKind.yearly, leap, DateTime(2029, 2, 28)), isFalse);
    expect(on(TaskRepeatKind.yearly, leap, DateTime(2032, 2, 29)), isTrue);
  });

  test('repeating tasks reset on a new day; none stays done', () async {
    add('Daily', DateTime(2026, 12, 6), kind: TaskRepeatKind.daily);
    add('Once', DateTime(2026, 12, 6));
    for (final t in state.incompleteTasks.toList()) {
      if (t.title == 'Daily' || t.title == 'Once') {
        await state.toggleTaskCompleted(t.id);
      }
    }
    expect(state.completedTasks.map((t) => t.title), contains('Daily'));

    clock.fixed = DateTime(2026, 12, 7, 10);
    final daily = state.incompleteTasks.singleWhere((t) => t.title == 'Daily');
    expect(daily.goldAwarded, isFalse);

    clock.fixed = _today;
    expect(state.completedTasks.map((t) => t.title), contains('Once'));
  });
}
