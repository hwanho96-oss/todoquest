import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/core/day_clock.dart';
import 'package:todoquest/models/goal_bundle.dart';
import 'package:todoquest/state/app_state.dart';
import 'package:todoquest/widgets/stats/goal_performance_results.dart';

class _FixedClock extends DayClock {
  const _FixedClock(this.fixed);

  final DateTime fixed;

  @override
  DateTime now() => fixed;
}

GoalItem _item(GoalPeriod period, {int target = 30}) => GoalItem(
  id: 'item_0',
  name: 'Reading',
  period: period,
  target: target,
  unit: '',
  step: 5,
);

void main() {
  late AppState state;

  setUp(() {
    state = AppState(dayClock: _FixedClock(DateTime(2026, 12, 31, 10)));
  });

  test('totalForPeriod sums the Monday-to-Sunday week', () {
    final item = _item(GoalPeriod.month);
    state.addGoalRecord(item, DateTime(2026, 12, 6), 1); // Sunday
    state.addGoalRecord(item, DateTime(2026, 12, 7), 2); // Monday
    state.addGoalRecord(item, DateTime(2026, 12, 13), 4); // Sunday
    state.addGoalRecord(item, DateTime(2026, 12, 14), 8); // Monday

    expect(
      state.totalForPeriod(item.id, GoalPeriod.week, DateTime(2026, 12, 10)),
      6,
    );
    expect(
      state.totalForPeriod(item.id, GoalPeriod.week, DateTime(2026, 12, 6)),
      1,
    );
  });

  test('totalForPeriod sums only the month of the anchor day', () {
    final item = _item(GoalPeriod.week);
    state.addGoalRecord(item, DateTime(2026, 11, 30), 1);
    state.addGoalRecord(item, DateTime(2026, 12, 1), 2);
    state.addGoalRecord(item, DateTime(2026, 12, 31), 4);
    state.addGoalRecord(item, DateTime(2027, 1, 1), 8);

    expect(
      state.totalForPeriod(item.id, GoalPeriod.month, DateTime(2026, 12, 15)),
      6,
    );
    expect(
      state.totalForPeriod('missing', GoalPeriod.month, DateTime(2026, 12, 15)),
      0,
    );
  });

  test('weekly goal viewed monthly multiplies target by overlapping weeks', () {
    final weekly = _item(GoalPeriod.week);
    final monthly = _item(GoalPeriod.month);

    // December 2026: Nov 30 (Mon) through Dec 28 (Mon) → 5 weeks.
    expect(weeksOverlappingMonth(DateTime(2026, 12, 8)), 5);
    expect(
      performanceTarget(weekly, GoalPeriod.month, DateTime(2026, 12, 8)),
      150,
    );

    // February 2027 starts on Monday and has exactly 4 weeks.
    expect(weeksOverlappingMonth(DateTime(2027, 2, 10)), 4);
    expect(
      performanceTarget(weekly, GoalPeriod.month, DateTime(2027, 2, 10)),
      120,
    );

    expect(
      performanceTarget(weekly, GoalPeriod.week, DateTime(2026, 12, 8)),
      30,
    );
    expect(
      performanceTarget(monthly, GoalPeriod.month, DateTime(2026, 12, 8)),
      30,
    );
    expect(
      performanceTarget(monthly, GoalPeriod.week, DateTime(2026, 12, 8)),
      30,
    );
  });
}
