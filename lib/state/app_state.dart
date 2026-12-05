import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/day_clock.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'task_item.dart';

const _prefBackgroundId = 'background_id';
const _prefIslandId = 'island_id';
const _prefIslandName = 'island_name';
const _prefGold = 'gold';
const _prefFirstLaunchDay = 'first_launch_day';
const _prefGoldGoal = 'gold_goal';

/// Root app state. Screens read the current [BackgroundPalette] from here.
class AppState extends ChangeNotifier {
  AppState({
    this._prefs,
    this.dayClock = const DayClock(),
  });

  SharedPreferences? _prefs;
  final DayClock dayClock;

  String _backgroundId = BackgroundPalettes.defaultId;
  String _islandId = ArtAssets.defaultIslandId;
  final String _characterId = ArtAssets.defaultCharacterId;

  /// Custom island name from prefs; null/empty means use l10n [defaultIslandName].
  String? _islandName;
  int _gold = 0;
  int _goldGoal = 200;
  DateTime? _firstLaunchDay;
  final List<TaskItem> _tasks = _buildSampleTasks();

  /// Ephemeral UI flag: home task sheet is expanded. Not persisted.
  bool _homeTasksExpanded = false;

  /// Session-only counter: incomplete → complete transitions.
  int _taskCompletedTick = 0;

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

  /// Persisted island name, or null when the localized default should be shown.
  String? get islandName {
    final name = _islandName;
    if (name == null || name.isEmpty) return null;
    return name;
  }

  int get gold => _gold;
  int get goldGoal => _goldGoal;

  BackgroundPalette get palette => BackgroundPalettes.resolve(_backgroundId);

  List<TaskItem> get tasks => List.unmodifiable(_tasks);

  List<TaskItem> get incompleteTasks =>
      _tasks.where((task) => !task.isCompleted).toList();

  List<TaskItem> get completedTasks =>
      _tasks.where((task) => task.isCompleted).toList();

  int get completedCount => completedTasks.length;

  int get totalCount => _tasks.length;

  /// Adventure day number since first launch (1-based).
  int get adventureDay {
    final first = _firstLaunchDay ?? dayClock.today();
    return dayClock.adventureDayNumber(first);
  }

  /// Incomplete tasks sorted by nearest scheduled time-of-day to [now].
  ///
  /// Uses [DayClock] for "now" and midnight-wrapping distance (23:50 ↔ 00:10).
  List<TaskItem> routineTasksNearestFirst({DateTime? now}) {
    final reference = now ?? dayClock.now();
    final pending = incompleteTasks.toList()
      ..sort((a, b) {
        final da = dayClock.circularMinuteDistance(a.scheduledTime, reference);
        final db = dayClock.circularMinuteDistance(b.scheduledTime, reference);
        return da.compareTo(db);
      });
    return pending;
  }

  /// Loads persisted preferences. Call once before [runApp] or right after.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _backgroundId =
        _prefs!.getString(_prefBackgroundId) ?? BackgroundPalettes.defaultId;
    _islandId =
        _prefs!.getString(_prefIslandId) ?? ArtAssets.defaultIslandId;
    final storedName = _prefs!.getString(_prefIslandName);
    _islandName =
        (storedName == null || storedName.isEmpty) ? null : storedName;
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

  /// Dev-only dummy todos (not l10n). Replace when real task storage lands.
  static List<TaskItem> _buildSampleTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      TaskItem(
        id: 'sample_1',
        title: 'Morning stretch', // DEV dummy — not localized
        scheduledTime: today.add(const Duration(hours: 7, minutes: 30)),
        goldReward: 10,
        memo: 'Light warm-up before coffee', // DEV dummy — not localized
      ),
      TaskItem(
        id: 'sample_2',
        title: 'Read 10 pages', // DEV dummy — not localized
        scheduledTime: today.add(const Duration(hours: 12, minutes: 0)),
        goldReward: 15,
        memo: 'Any chapter is fine', // DEV dummy — not localized
      ),
      TaskItem(
        id: 'sample_3',
        title: 'Walk outside', // DEV dummy — not localized
        scheduledTime: today.add(const Duration(hours: 18, minutes: 0)),
        goldReward: 10,
      ),
      TaskItem(
        id: 'sample_4',
        title: 'Plan tomorrow', // DEV dummy — not localized
        scheduledTime: today.add(const Duration(hours: 21, minutes: 30)),
        goldReward: 5,
        memo: 'Three top priorities', // DEV dummy — not localized
      ),
    ];
  }
}
