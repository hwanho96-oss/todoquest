import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../core/app_rules.dart';
import '../core/date_key.dart';
import '../core/day_clock.dart';
import '../models/goal_bundle.dart';
import 'storage_keys.dart';

/// Per-day goal records (persisted) and stopwatches (session only, so an
/// app restart resets running timers).
mixin GoalRecordStore on ChangeNotifier {
  DayClock get dayClock;

  AnalyticsService get analytics;

  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  /// itemId → (`YYYY-MM-DD` → recorded total, never negative).
  final Map<String, Map<String, int>> _goalRecords = {};

  /// itemId → wall-clock start of a running stopwatch.
  final Map<String, DateTime> _goalTimerStarts = {};

  /// itemId → leftover seconds (< 60) carried into the next stop.
  final Map<String, int> _goalTimerRemainSeconds = {};

  /// Record map key for a calendar [day].
  static String dayKey(DateTime day) => dateKey(day);

  /// Clears saved goal records and any running stopwatch state.
  void resetGoalRecordsToInitial() {
    _goalRecords.clear();
    _goalTimerStarts.clear();
    _goalTimerRemainSeconds.clear();
  }

  @protected
  void loadGoalRecords(SharedPreferences prefs) {
    _goalRecords.clear();
    final raw = readString(prefs, StorageKeys.goalRecords);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      decoded.forEach((itemId, days) {
        _goalRecords[itemId] = {
          for (final e in (days as Map<String, dynamic>).entries)
            e.key: e.value as int,
        };
      });
    } catch (e) {
      _goalRecords.clear();
      debugPrint('Ignoring broken ${StorageKeys.goalRecords}: $e');
    }
  }

  /// Copies records of [sourceId] to [targetId] when [targetId] has none.
  @protected
  void copyGoalRecords(String sourceId, String targetId) {
    final source = _goalRecords[sourceId];
    if (source == null || _goalRecords.containsKey(targetId)) return;
    _goalRecords[targetId] = Map<String, int>.of(source);
  }

  @protected
  Future<void> saveGoalRecords() => _saveGoalRecords();

  Future<void> _saveGoalRecords() async {
    final prefs = storagePrefs;
    if (prefs == null) return;
    await prefs.setString(StorageKeys.goalRecords, jsonEncode(_goalRecords));
  }

  static DateTime _dateOnly(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  /// First and last calendar day of [period] containing [anchorDay].
  static (DateTime, DateTime) periodRange(
    GoalPeriod period,
    DateTime anchorDay,
  ) {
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
  int periodTotal(GoalItem item, DateTime anchorDay) =>
      totalForPeriod(item.id, item.period, anchorDay);

  /// Sum of [itemId]'s records over the [period] containing [anchorDay].
  int totalForPeriod(String itemId, GoalPeriod period, DateTime anchorDay) {
    final records = _goalRecords[itemId];
    if (records == null) return 0;
    final (start, end) = periodRange(period, anchorDay);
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
  void addGoalRecord(
    GoalItem item,
    DateTime day,
    int delta, {
    GoalKind kind = GoalKind.amount,
  }) => _applyGoalRecord(
    item,
    day,
    delta,
    kind: kind,
    direction: delta < 0
        ? AnalyticsValues.directionMinus
        : AnalyticsValues.directionPlus,
  );

  void _applyGoalRecord(
    GoalItem item,
    DateTime day,
    int delta, {
    required GoalKind kind,
    required String direction,
  }) {
    final date = _dateOnly(day);
    if (date.isAfter(dayClock.today())) return;
    final records = _goalRecords.putIfAbsent(item.id, () => {});
    final key = dayKey(date);
    final current = records[key] ?? 0;
    final next = current + delta < 0 ? 0 : current + delta;
    if (next == current) return;
    records[key] = next;
    analytics.logEvent(AnalyticsEvents.goalRecordAdded, {
      AnalyticsParams.goalKind: kind.name,
      AnalyticsParams.direction: direction,
    });
    unawaited(_saveGoalRecords());
    notifyListeners();
  }

  /// Removes stored records and stopwatch state for [itemIds], then saves.
  Future<void> deleteGoalItemData(Iterable<String> itemIds) async {
    for (final itemId in itemIds) {
      _goalRecords.remove(itemId);
      _goalTimerStarts.remove(itemId);
      _goalTimerRemainSeconds.remove(itemId);
    }
    await _saveGoalRecords();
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
      _applyGoalRecord(
        item,
        dayClock.today(),
        minutes,
        kind: GoalKind.time,
        direction: AnalyticsValues.directionTimer,
      );
    } else {
      notifyListeners();
    }
  }
}
