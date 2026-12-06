import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_rules.dart';
import '../core/day_clock.dart';
import '../models/task_draft.dart';
import '../models/task_repeat.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'goal_bundle_store.dart';
import 'goal_record_store.dart';
import 'sample_tasks.dart';
import 'task_item.dart';

const _prefBackgroundId = 'background_id';
const _prefIslandId = 'island_id';
const _prefIslandName = 'island_name';
const _prefGold = 'gold';
const _prefFirstLaunchDay = 'first_launch_day';
const _prefGoldGoal = 'gold_goal';

/// Root app state. Screens read the current [BackgroundPalette] from here.
class AppState extends ChangeNotifier with GoalBundleStore, GoalRecordStore {
  AppState({this._prefs, this.dayClock = const DayClock()});

  SharedPreferences? _prefs;
  @override
  final DayClock dayClock;

  String _backgroundId = BackgroundPalettes.defaultId;
  String _islandId = ArtAssets.defaultIslandId;
  final String _characterId = ArtAssets.defaultCharacterId;

  /// Custom island name from prefs; null/empty means use l10n [defaultIslandName].
  String? _islandName;
  int _gold = 0;
  int _goldGoal = 200;
  DateTime? _firstLaunchDay;

  /// Seeds dev dummy tasks on startup until real storage lands.
  static const bool _seedSampleTasks = true;

  late final List<TaskItem> _tasks = _seedSampleTasks
      ? buildSampleTasks(dayClock.today())
      : <TaskItem>[];

  /// Quest-day when repeating tasks were last reset to incomplete.
  DateTime? _lastRolloverDay;

  /// Last id timestamp; clock ticks can repeat, so ids are bumped to stay unique.
  int _lastTaskMicros = 0;

  /// Ephemeral UI flag: home task sheet is expanded. Not persisted.
  bool _homeTasksExpanded = false;

  /// Session-only counter: incomplete → complete transitions.
  int _taskCompletedTick = 0;

  /// Session-only counter: bumped to ask home to briefly show the task sheet.
  int _taskOverviewTick = 0;

  /// Session-only: welcome speech bubble consumed after first home show.
  bool _welcomeBubbleConsumed = false;

  /// Session-only: home island long-press selection mode.
  bool _islandSelecting = false;

  /// Session-only preview island while [islandSelecting] is true.
  String _islandSelectPreviewId = ArtAssets.defaultIslandId;

  String get backgroundId => _backgroundId;
  String get islandId => _islandId;
  String get characterId => _characterId;

  /// Whether the home island is in swipe-to-preview selection mode.
  bool get islandSelecting => _islandSelecting;

  /// Island id shown while selecting (not persisted until confirmed).
  String get islandSelectPreviewId => _islandSelectPreviewId;

  /// Whether the home fullscreen task sheet is open (session-only).
  bool get homeTasksExpanded => _homeTasksExpanded;

  /// Bumped only when a task flips incomplete → complete (not on undo).
  int get taskCompletedTick => _taskCompletedTick;

  /// Bumped by [requestTaskOverview]; home opens the task sheet on change.
  int get taskOverviewTick => _taskOverviewTick;

  /// Persisted island name, or null when the localized default should be shown.
  String? get islandName {
    final name = _islandName;
    if (name == null || name.isEmpty) return null;
    return name;
  }

  int get gold => _gold;
  int get goldGoal => _goldGoal;

  BackgroundPalette get palette => BackgroundPalettes.resolve(_backgroundId);

  /// Tasks due on today's quest-day (single filter for every task getter).
  List<TaskItem> _todayTasks() {
    final today = dayClock.today();
    _rolloverIfNeeded(today);
    return _tasks.where((t) => t.isDueOn(today, dayClock)).toList();
  }

  /// Resets repeating tasks when the quest-day changes. No notify (getter).
  void _rolloverIfNeeded(DateTime today) {
    final last = _lastRolloverDay;
    _lastRolloverDay = today;
    if (last == null || last == today) return;
    for (final task in _tasks) {
      if (task.repeatKind == TaskRepeatKind.none) continue;
      task.isCompleted = false;
      task.goldAwarded = false;
    }
  }

  List<TaskItem> get tasks => List.unmodifiable(_todayTasks());

  List<TaskItem> get incompleteTasks =>
      _todayTasks().where((task) => !task.isCompleted).toList();

  List<TaskItem> get completedTasks =>
      _todayTasks().where((task) => task.isCompleted).toList();

  int get completedCount => completedTasks.length;

  int get totalCount => _todayTasks().length;

  /// Adventure day number since first launch (1-based).
  int get adventureDay {
    final first = _firstLaunchDay ?? dayClock.today();
    return dayClock.adventureDayNumber(first);
  }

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
        goldReward: AppRules.defaultTaskGold,
        memo: draft.checklist.isEmpty ? null : draft.checklist.join(', '),
      ),
    );
    notifyListeners();
  }

  /// Loads persisted preferences. Call once before [runApp] or right after.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _backgroundId =
        _prefs!.getString(_prefBackgroundId) ?? BackgroundPalettes.defaultId;
    _islandId = _prefs!.getString(_prefIslandId) ?? ArtAssets.defaultIslandId;
    final storedName = _prefs!.getString(_prefIslandName);
    _islandName = (storedName == null || storedName.isEmpty)
        ? null
        : storedName;
    _gold = _prefs!.getInt(_prefGold) ?? 0;
    _goldGoal = _prefs!.getInt(_prefGoldGoal) ?? 200;

    final stored = _prefs!.getString(_prefFirstLaunchDay);
    if (stored != null) {
      _firstLaunchDay = DateTime.tryParse(stored);
    }
    if (_firstLaunchDay == null) {
      _firstLaunchDay = dayClock.today();
      await _prefs!.setString(
        _prefFirstLaunchDay,
        _firstLaunchDay!.toIso8601String(),
      );
    }

    notifyListeners();
  }

  /// Shows or hides the fullscreen home task sheet. Not written to prefs.
  void setHomeTasksExpanded(bool value) {
    if (_homeTasksExpanded == value) return;
    _homeTasksExpanded = value;
    notifyListeners();
  }

  /// Asks home to show the fullscreen task sheet briefly. Not written to prefs.
  void requestTaskOverview() {
    _taskOverviewTick++;
    notifyListeners();
  }

  /// Returns true once per app session for the home welcome bubble.
  bool consumeWelcomeBubble() {
    if (_welcomeBubbleConsumed) return false;
    _welcomeBubbleConsumed = true;
    return true;
  }

  /// Enters or leaves island selection mode. Entering seeds preview to current.
  void setIslandSelecting(bool value) {
    if (_islandSelecting == value) return;
    if (value) {
      _islandSelectPreviewId = _islandId;
    }
    _islandSelecting = value;
    notifyListeners();
  }

  /// Updates the in-selection preview island (no persist).
  void setIslandSelectPreviewId(String id) {
    if (!_islandSelecting || _islandSelectPreviewId == id) return;
    _islandSelectPreviewId = id;
    notifyListeners();
  }

  /// Persists the preview island and exits selection mode.
  Future<void> confirmIslandSelection() async {
    if (!_islandSelecting) return;
    final preview = _islandSelectPreviewId;
    _islandSelecting = false;
    notifyListeners();
    await setIslandId(preview);
  }

  Future<void> setBackgroundId(String id) async {
    if (_backgroundId == id) return;
    _backgroundId = id;
    notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_prefBackgroundId, id);
  }

  Future<void> setIslandId(String id) async {
    if (_islandId == id) return;
    _islandId = id;
    notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_prefIslandId, id);
  }

  /// Saves a custom island name for later onboarding. Empty clears to default.
  Future<void> setIslandName(String name) async {
    final trimmed = name.trim();
    final next = trimmed.isEmpty ? null : trimmed;
    if (_islandName == next) return;
    _islandName = next;
    notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    if (next == null) {
      await _prefs!.remove(_prefIslandName);
    } else {
      await _prefs!.setString(_prefIslandName, next);
    }
  }

  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return;

    final task = _tasks[index];
    if (task.isCompleted) {
      task.isCompleted = false;
      notifyListeners();
      return;
    }

    task.isCompleted = true;
    _taskCompletedTick++;
    if (!task.goldAwarded) {
      task.goldAwarded = true;
      _gold += task.goldReward;
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setInt(_prefGold, _gold);
    }
    notifyListeners();
  }
}
