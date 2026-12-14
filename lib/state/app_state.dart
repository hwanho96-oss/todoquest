import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/analytics_service.dart';
import '../core/day_clock.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'goal_bundle_store.dart';
import 'goal_record_store.dart';
import 'shop_store.dart';
import 'task_store.dart';

const _prefBackgroundId = 'background_id';
const _prefIslandId = 'island_id';
const _prefIslandName = 'island_name';
const _prefGold = 'gold';
const _prefFirstLaunchDay = 'first_launch_day';
const _prefGoldGoal = 'gold_goal';

/// Root app state. Screens read the current [BackgroundPalette] from here.
class AppState extends ChangeNotifier
    with TaskStore, GoalBundleStore, GoalRecordStore, ShopStore {
  AppState({
    this._prefs,
    this.dayClock = const DayClock(),
    this.analytics = const NoopAnalyticsService(),
  });

  SharedPreferences? _prefs;
  @override
  final DayClock dayClock;

  /// Event sink for core actions; Noop unless main wires Firebase in.
  @override
  final AnalyticsService analytics;

  /// Null until [init] has loaded data, so saves never overwrite unread storage.
  @override
  SharedPreferences? get storagePrefs => _loaded ? _prefs : null;
  bool _loaded = false;

  String _backgroundId = BackgroundPalettes.defaultId;
  String _islandId = ArtAssets.defaultIslandId;
  final String _characterId = ArtAssets.defaultCharacterId;

  /// Custom island name from prefs; null/empty means use l10n [defaultIslandName].
  String? _islandName;
  int _gold = 0;
  int _goldGoal = 200;
  DateTime? _firstLaunchDay;

  /// Ephemeral UI flag: home task sheet is expanded. Not persisted.
  bool _homeTasksExpanded = false;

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

  /// Bumped by [requestTaskOverview]; home opens the task sheet on change.
  int get taskOverviewTick => _taskOverviewTick;

  /// Persisted island name, or null when the localized default should be shown.
  String? get islandName {
    final name = _islandName;
    if (name == null || name.isEmpty) return null;
    return name;
  }

  @override
  int get gold => _gold;
  int get goldGoal => _goldGoal;

  BackgroundPalette get palette => BackgroundPalettes.resolve(_backgroundId);

  /// Adventure day number since first launch (1-based).
  int get adventureDay {
    final first = _firstLaunchDay ?? dayClock.today();
    return dayClock.adventureDayNumber(first);
  }

  /// Loads persisted preferences. Call once before [runApp] or right after.
  Future<void> init() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    _backgroundId =
        prefs.getString(_prefBackgroundId) ?? BackgroundPalettes.defaultId;
    _islandId = prefs.getString(_prefIslandId) ?? ArtAssets.defaultIslandId;
    final storedName = prefs.getString(_prefIslandName);
    _islandName = (storedName == null || storedName.isEmpty)
        ? null
        : storedName;
    _gold = prefs.getInt(_prefGold) ?? 0;
    _goldGoal = prefs.getInt(_prefGoldGoal) ?? 200;

    final stored = prefs.getString(_prefFirstLaunchDay);
    if (stored != null) {
      _firstLaunchDay = DateTime.tryParse(stored);
    }
    if (_firstLaunchDay == null) {
      _firstLaunchDay = dayClock.today();
      await prefs.setString(
        _prefFirstLaunchDay,
        _firstLaunchDay!.toIso8601String(),
      );
    }

    loadTasks(prefs);
    loadBundles(prefs);
    loadGoalRecords(prefs);
    loadShop(prefs);
    _loaded = true;

    notifyListeners();
  }

  @override
  Future<void> awardGold(int amount) async {
    _gold += amount;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt(_prefGold, _gold);
  }

  /// Subtracts [amount] light power and persists. Caller must check the balance.
  @override
  Future<void> spendGold(int amount) async {
    _gold -= amount;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt(_prefGold, _gold);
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
}
