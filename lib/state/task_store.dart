import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../core/app_rules.dart';
import '../core/date_key.dart';
import '../core/day_clock.dart';
import '../l10n/app_localizations.dart';
import '../models/task_draft.dart';
import '../models/task_repeat.dart';
import 'sample_tasks.dart';
import 'storage_keys.dart';
import 'task_item.dart';

/// Tasks, repeat rollover and first-completion flag, persisted to prefs.
mixin TaskStore on ChangeNotifier {
  DayClock get dayClock;

  AnalyticsService get analytics;

  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  /// Credits [amount] gold for a first-time completion.
  @protected
  Future<void> awardGold(int amount);

  /// Grants XP for a rewarded task completion.
  Future<bool> gainXp(int amount);

  /// Extra light power added to a first-time todo completion reward.
  int get taskCompletionLightBonus => 0;

  /// True when premium lifts the free-plan task count limit.
  bool get isPremium;

  /// Seeds the localized starter task only when no task list was ever saved.
  static const bool _seedSampleTasks = true;

  late final List<TaskItem> _tasks = _seedSampleTasks
      ? buildSampleTasks(dayClock.today(), _sampleTaskTitle())
      : <TaskItem>[];

  /// Device language title for the starter task; unsupported codes fall back to en.
  static String _sampleTaskTitle() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    const supported = {'en', 'ja', 'ko', 'zh'};
    final resolved = supported.contains(code) ? code : 'en';
    return lookupAppLocalizations(Locale(resolved)).sampleTaskWakeUp;
  }

  /// Quest-day when repeating tasks were last reset to incomplete.
  DateTime? _lastRolloverDay;

  bool _firstTaskCompleted = false;

  /// Last id timestamp; clock ticks can repeat, so ids are bumped to stay unique.
  int _lastTaskMicros = 0;

  /// Session-only counter: incomplete → complete transitions.
  int _taskCompletedTick = 0;

  /// Bumped only when a task flips incomplete → complete (not on undo).
  int get taskCompletedTick => _taskCompletedTick;

  /// Session-only counter: completions whose [TaskItem.goldAwarded] was false.
  int _battleAttackTick = 0;

  /// Bumped only on the first completion that can award light power.
  /// Rechecking a task that already awarded light power leaves this unchanged.
  int get battleAttackTick => _battleAttackTick;

  /// True once any task was ever completed (kept after undo).
  bool get hasCompletedFirstTask => _firstTaskCompleted;

  /// Tasks due on today's quest-day (single filter for every task getter).
  List<TaskItem> _todayTasks() {
    final today = dayClock.today();
    _rolloverIfNeeded(today);
    return _tasks.where((t) => t.isDueOn(today, dayClock)).toList();
  }

  /// Resets repeating tasks when the quest-day changes. No notify (getter).
  void _rolloverIfNeeded(DateTime today) {
    final last = _lastRolloverDay;
    if (last == today) return;
    _lastRolloverDay = today;
    if (last != null) {
      for (final task in _tasks) {
        if (task.repeatKind == TaskRepeatKind.none) continue;
        task.isCompleted = false;
        task.goldAwarded = false;
        task.goldReward = AppRules.pickTaskReward();
      }
      unawaited(_saveTasks());
    }
    unawaited(_saveLastRolloverDay());
  }

  List<TaskItem> get tasks => List.unmodifiable(_todayTasks());

  List<TaskItem> get incompleteTasks =>
      _todayTasks().where((task) => !task.isCompleted).toList();

  List<TaskItem> get completedTasks =>
      _todayTasks().where((task) => task.isCompleted).toList();

  int get completedCount => completedTasks.length;

  int get totalCount => _todayTasks().length;

  /// Light power still unclaimed on today's list (`goldAwarded == false`).
  int get unawardedLightPowerToday {
    var sum = 0;
    for (final task in _todayTasks()) {
      if (!task.goldAwarded) sum += task.goldReward;
    }
    return sum;
  }

  /// Stored tasks that still count toward the free-plan limit.
  ///
  /// Repeating tasks always count. One-off tasks count from today onward;
  /// past one-off tasks are excluded whether or not they are completed.
  int get activeTaskCount {
    final today = dayClock.today();
    final day = DateTime(today.year, today.month, today.day);
    var count = 0;
    for (final task in _tasks) {
      if (task.repeatKind != TaskRepeatKind.none || !task.date.isBefore(day)) {
        count++;
      }
    }
    return count;
  }

  /// Free plan cannot add once [activeTaskCount] reaches [AppRules.freeTaskLimit].
  bool get hasReachedFreeTaskLimit =>
      !isPremium && activeTaskCount >= AppRules.freeTaskLimit;

  /// Incomplete tasks sorted by nearest scheduled time-of-day to [now].
  ///
  /// Uses [DayClock] for "now" and midnight-wrapping distance (23:50 ↔ 00:10).
  /// Tasks without a time come after all timed ones, in insertion order.
  List<TaskItem> routineTasksNearestFirst({DateTime? now}) {
    final reference = now ?? dayClock.now();
    final pending = incompleteTasks;
    final timed = pending.where((t) => t.hasTime).toList()
      ..sort((a, b) {
        final da = dayClock.circularMinuteDistance(a.scheduledTime, reference);
        final db = dayClock.circularMinuteDistance(b.scheduledTime, reference);
        return da.compareTo(db);
      });
    return [...timed, ...pending.where((t) => !t.hasTime)];
  }

  /// Adds a user-created task from the create form.
  void addTask(TaskDraft draft) {
    if (hasReachedFreeTaskLimit) return;
    final date = DateTime(draft.date.year, draft.date.month, draft.date.day);
    final time = draft.time;
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastTaskMicros = now > _lastTaskMicros ? now : _lastTaskMicros + 1;
    _tasks.add(
      TaskItem(
        id: 'task_$_lastTaskMicros',
        title: draft.title,
        scheduledTime: time == null
            ? date
            : date.add(Duration(hours: time.hour, minutes: time.minute)),
        hasTime: time != null,
        date: date,
        repeatKind: draft.repeatKind,
        weekDays: List.unmodifiable(draft.weekDays),
        checklist: List.unmodifiable(draft.checklist),
        tagId: draft.tag?.id,
        goldReward: AppRules.pickTaskReward(),
        memo: draft.checklist.isEmpty ? null : draft.checklist.join(', '),
      ),
    );
    analytics.logEvent(AnalyticsEvents.taskCreated, {
      AnalyticsParams.repeatKind: draft.repeatKind.name,
      AnalyticsParams.weekDayCount: draft.weekDays.length,
      AnalyticsParams.hasTime: AnalyticsValues.flag(time != null),
      AnalyticsParams.checklistCount: draft.checklist.length,
      AnalyticsParams.hasTag: AnalyticsValues.flag(draft.tag != null),
    });
    unawaited(_saveTasks());
    notifyListeners();
  }

  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return;

    final task = _tasks[index];
    if (task.isCompleted) {
      task.isCompleted = false;
      notifyListeners();
      await _saveTasks();
      return;
    }

    task.isCompleted = true;
    _taskCompletedTick++;
    analytics.logEvent(AnalyticsEvents.taskCompleted, {
      AnalyticsParams.repeatKind: task.repeatKind.name,
    });
    if (!task.goldAwarded) {
      _battleAttackTick++;
      task.goldAwarded = true;
      await awardGold(task.goldReward + taskCompletionLightBonus);
      await gainXp(AppRules.xpPerTaskCompletion);
    }
    if (!_firstTaskCompleted) {
      _firstTaskCompleted = true;
      analytics.logEvent(AnalyticsEvents.firstTaskCompleted);
      await storagePrefs?.setBool(StorageKeys.firstTaskCompleted, true);
    }
    notifyListeners();
    await _saveTasks();
  }

  /// Removes the task with [taskId] entirely, including repeating tasks.
  ///
  /// Gold and today's earned light power stay unchanged. Unknown ids do nothing.
  Future<void> deleteTask(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return;
    _tasks.removeAt(index);
    await _saveTasks();
    notifyListeners();
  }

  /// Restores the first-launch task list and completion flags.
  void resetTasksToInitial() {
    _tasks
      ..clear()
      ..addAll(buildSampleTasks(dayClock.today(), _sampleTaskTitle()));
    _lastRolloverDay = null;
    _firstTaskCompleted = false;
    _taskCompletedTick = 0;
    _battleAttackTick = 0;
  }

  /// Restores tasks; keeps the sample seed only when the key never existed.
  @protected
  void loadTasks(SharedPreferences prefs) {
    if (prefs.containsKey(StorageKeys.tasks)) {
      final raw = readString(prefs, StorageKeys.tasks);
      _tasks
        ..clear()
        ..addAll(
          raw == null
              ? const <TaskItem>[]
              : decodeJsonList(raw, TaskItem.fromJson, StorageKeys.tasks),
        );
    }
    _lastRolloverDay = parseDateKey(
      readString(prefs, StorageKeys.lastRolloverDay),
    );
    _firstTaskCompleted =
        readBool(prefs, StorageKeys.firstTaskCompleted) ?? false;
  }

  Future<void> _saveTasks() async {
    final prefs = storagePrefs;
    if (prefs == null) return;
    await prefs.setString(
      StorageKeys.tasks,
      jsonEncode([for (final t in _tasks) t.toJson()]),
    );
  }

  Future<void> _saveLastRolloverDay() async {
    final day = _lastRolloverDay;
    final prefs = storagePrefs;
    if (prefs == null || day == null) return;
    await prefs.setString(StorageKeys.lastRolloverDay, dateKey(day));
  }
}
