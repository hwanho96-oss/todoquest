import 'package:flutter/foundation.dart';

import '../core/app_rules.dart';
import '../core/day_clock.dart';
import '../models/goal_bundle.dart';

/// Per-day goal records and stopwatches (session only, not persisted).
mixin GoalRecordStore on ChangeNotifier {
  DayClock get dayClock;

  /// itemId → (`YYYY-MM-DD` → recorded total, never negative).
  final Map<String, Map<String, int>> _goalRecords = {};

  /// itemId → wall-clock start of a running stopwatch.
  final Map<String, DateTime> _goalTimerStarts = {};

  /// itemId → leftover seconds (< 60) carried into the next stop.
  final Map<String, int> _goalTimerRemainSeconds = {};

  /// Record map key for a calendar [day].
  static String dayKey(DateTime day) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${day.year.toString().padLeft(4, '0')}-'
        '${two(day.month)}-${two(day.day)}';
  }

  static DateTime _dateOnly(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  /// First and last calendar day of [period] containing [anchorDay].
  static (DateTime, DateTime) periodRange(GoalPeriod period, DateTime anchorDay) {
    final day = _dateOnly(anchorDay);
    switch (period) {
      case GoalPeriod.week:
        final offset = (day.weekday - AppRules.weekStartsOn + 7) % 7;
        final start = DateTime(day.year, day.month, day.day - offset);
        return (start, DateTime(start.year, start.month, start.day + 6));
      case GoalPeriod.month:
        return (
          DateTime(day.year, day.month),
          DateTime(day.year, day.month + 1, 0),
        );
    }
  }

  int recordedOn(String itemId, DateTime day) =>
      _goalRecords[itemId]?[dayKey(day)] ?? 0;

  /// Sum of records over the week / month of [item.period] around [anchorDay].
  int periodTotal(GoalItem item, DateTime anchorDay) {
    final records = _goalRecords[item.id];
    if (records == null) return 0;
    final (start, end) = periodRange(item.period, anchorDay);
    var total = 0;
    for (
      var d = start;
      !d.isAfter(end);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      total += records[dayKey(d)] ?? 0;
    }
    return total;
  }

  /// Adds [delta] to [day]'s record (floored at 0). Days after today are ignored.
  void addGoalRecord(GoalItem item, DateTime day, int delta) {
    final date = _dateOnly(day);
    if (date.isAfter(dayClock.today())) return;
    final records = _goalRecords.putIfAbsent(item.id, () => {});
    final key = dayKey(date);
    final current = records[key] ?? 0;
    final next = current + delta < 0 ? 0 : current + delta;
    if (next == current) return;
    records[key] = next;
    notifyListeners();
  }

  DateTime? goalTimerStartedAt(String itemId) => _goalTimerStarts[itemId];

  /// Starts [itemId]'s stopwatch; no-op while it is already running.
  void startGoalTimer(String itemId) {
    if (_goalTimerStarts.containsKey(itemId)) return;
    _goalTimerStarts[itemId] = dayClock.now();
    notifyListeners();
  }

  /// Stops [item]'s stopwatch and records whole minutes on today.
  void stopGoalTimer(GoalItem item) {
    final startedAt = _goalTimerStarts.remove(item.id);
    if (startedAt == null) return;
    final elapsed = dayClock.now().difference(startedAt).inSeconds;
    final total =
        (elapsed < 0 ? 0 : elapsed) + (_goalTimerRemainSeconds[item.id] ?? 0);
    _goalTimerRemainSeconds[item.id] = total % 60;
    final minutes = total ~/ 60;
    if (minutes > 0) {
      addGoalRecord(item, dayClock.today(), minutes);
    } else {
      notifyListeners();
    }
  }
}
