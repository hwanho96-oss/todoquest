import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';

class _FakeClock extends DayClock {
  _FakeClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

GoalItem _item(GoalPeriod period, {String id = 'item_0'}) => GoalItem(
  id: id,
  name: 'Water',
  period: period,
  target: 700,
  unit: 'ml',
  step: 100,
);

void main() {
  late _FakeClock clock;
  late AppState state;

  setUp(() {
    clock = _FakeClock(DateTime(2026, 12, 31, 10));
    state = AppState(dayClock: clock);
  });

  test('records add on the same day and never go below zero', () {
    final item = _item(GoalPeriod.week);
    final day = DateTime(2026, 12, 6);
    state.addGoalRecord(item, day, 100);
    state.addGoalRecord(item, day, 100);
    expect(state.recordedOn(item.id, day), 200);
    state.addGoalRecord(item, day, -300);
    expect(state.recordedOn(item.id, day), 0);
  });

  test('records after today are ignored', () {
    final item = _item(GoalPeriod.week);
    final future = DateTime(2027, 1, 1);
    state.addGoalRecord(item, future, 100);
    expect(state.recordedOn(item.id, future), 0);
  });

  test('weekly total runs Monday to Sunday', () {
    final item = _item(GoalPeriod.week);
    state.addGoalRecord(item, DateTime(2026, 12, 1), 100);
    state.addGoalRecord(item, DateTime(2026, 12, 6), 200);
    state.addGoalRecord(item, DateTime(2026, 12, 7), 400);
    expect(state.periodTotal(item, DateTime(2026, 12, 1)), 300);
    expect(state.periodTotal(item, DateTime(2026, 12, 6)), 300);
    expect(state.periodTotal(item, DateTime(2026, 12, 7)), 400);
  });

  test('monthly total counts only the same month', () {
    final item = _item(GoalPeriod.month);
    state.addGoalRecord(item, DateTime(2026, 11, 30), 100);
    state.addGoalRecord(item, DateTime(2026, 12, 1), 200);
    state.addGoalRecord(item, DateTime(2026, 12, 31), 300);
    expect(state.periodTotal(item, DateTime(2026, 12, 15)), 500);
    expect(state.periodTotal(item, DateTime(2026, 11, 1)), 100);
  });

  test('stopwatch records whole minutes on today and carries seconds', () {
    final item = _item(GoalPeriod.week);
    final today = clock.today();

    state.startGoalTimer(item.id);
    final startedAt = state.goalTimerStartedAt(item.id);
    clock.current = clock.current.add(const Duration(seconds: 10));
    state.startGoalTimer(item.id);
    expect(state.goalTimerStartedAt(item.id), startedAt);

    clock.current = clock.current.add(const Duration(seconds: 55));
    state.stopGoalTimer(item);
    expect(state.goalTimerStartedAt(item.id), isNull);
    expect(state.recordedOn(item.id, today), 1);

    state.startGoalTimer(item.id);
    clock.current = clock.current.add(const Duration(seconds: 55));
    state.stopGoalTimer(item);
    expect(state.recordedOn(item.id, today), 2);
  });
}
