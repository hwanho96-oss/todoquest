import 'package:rrule/rrule.dart';

import '../models/task_repeat.dart';
import 'day_clock.dart';

/// Builds the [RecurrenceRule] for [kind] anchored on [date]'s weekday / day.
///
/// Returns null for [TaskRepeatKind.none]. Missing days (31st, Feb 29) follow
/// rrule defaults: that month / year is skipped.
RecurrenceRule? recurrenceRuleFor(TaskRepeatKind kind, DateTime date) {
  switch (kind) {
    case TaskRepeatKind.none:
      return null;
    case TaskRepeatKind.daily:
      return RecurrenceRule(frequency: Frequency.daily);
    case TaskRepeatKind.weekly:
      return RecurrenceRule(
        frequency: Frequency.weekly,
        byWeekDays: [ByWeekDayEntry(date.weekday)],
      );
    case TaskRepeatKind.monthly:
      return RecurrenceRule(
        frequency: Frequency.monthly,
        byMonthDays: [date.day],
      );
    case TaskRepeatKind.yearly:
      return RecurrenceRule(
        frequency: Frequency.yearly,
        byMonths: [date.month],
        byMonthDays: [date.day],
      );
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whether a task starting on [startDate] with [kind] is due on [day].
///
/// Both dates are treated as calendar dates (time-of-day ignored).
bool occursOn(
  TaskRepeatKind kind,
  DateTime startDate,
  DateTime day,
  DayClock clock,
) {
  final start = _dateOnly(startDate);
  final target = _dateOnly(day);
  if (clock.daysBetween(start, target) < 0) return false;

  final rule = recurrenceRuleFor(kind, start);
  if (rule == null) return clock.isSameDay(start, target);

  final utcTarget = target.copyWith(isUtc: true);
  final hits = rule.getInstances(
    start: start.copyWith(isUtc: true),
    after: utcTarget,
    includeAfter: true,
    before: utcTarget,
    includeBefore: true,
  );
  return hits.any((hit) {
    final local = _dateOnly(hit.copyWith(isUtc: false));
    return clock.isSameDay(local, target);
  });
}
