import 'package:rrule/rrule.dart';

import '../models/task_repeat.dart';
import 'day_clock.dart';

/// Sorted, de-duplicated weekdays (1=Mon … 7=Sun) for a weekly repeat.
///
/// Empty (legacy data) falls back to [date]'s weekday.
List<int> normalizeWeekDays(List<int> weekDays, DateTime date) {
  final days = weekDays.where((d) => d >= 1 && d <= 7).toSet().toList()..sort();
  return days.isEmpty ? [date.weekday] : days;
}

/// Builds the [RecurrenceRule] for [kind] anchored on [date]'s weekday / day.
///
/// Weekly uses [weekDays] (see [normalizeWeekDays]). Returns null for
/// [TaskRepeatKind.none]. Missing days (31st, Feb 29) follow rrule defaults:
/// that month / year is skipped.
RecurrenceRule? recurrenceRuleFor(
  TaskRepeatKind kind,
  DateTime date, {
  List<int> weekDays = const [],
}) {
  switch (kind) {
    case TaskRepeatKind.none:
      return null;
    case TaskRepeatKind.daily:
      return RecurrenceRule(frequency: Frequency.daily);
    case TaskRepeatKind.weekly:
      return RecurrenceRule(
        frequency: Frequency.weekly,
        byWeekDays: [
          for (final d in normalizeWeekDays(weekDays, date)) ByWeekDayEntry(d),
        ],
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
/// Both dates are treated as calendar dates (time-of-day ignored). A start
/// date whose weekday is not in [weekDays] is not itself an occurrence.
bool occursOn(
  TaskRepeatKind kind,
  DateTime startDate,
  DateTime day,
  DayClock clock, {
  List<int> weekDays = const [],
}) {
  final start = _dateOnly(startDate);
  final target = _dateOnly(day);
  if (clock.daysBetween(start, target) < 0) return false;

  final rule = recurrenceRuleFor(kind, start, weekDays: weekDays);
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
