import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/analytics_service.dart';
import '../core/app_rules.dart';
import '../core/date_key.dart';
import '../core/day_clock.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'goal_bundle_store.dart';
import 'goal_record_store.dart';
import 'my_home_store.dart';
import 'shop_store.dart';
import 'battle_store.dart';
import 'storage_keys.dart';
import 'task_store.dart';

const _prefBackgroundId = 'background_id';
const _prefIslandId = 'island_id';
const _prefIslandName = 'island_name';
const _prefGold = 'gold';
const _prefFirstLaunchDay = 'first_launch_day';
const _prefGoldGoal = 'gold_goal';

/// Root app state. Screens read the current [BackgroundPalette] from here.
class AppState extends ChangeNotifier
    with
        TaskStore,
        GoalBundleStore,
        GoalRecordStore,
        ShopStore,
        BattleStore,
        MyHomeStore {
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
  int _goldGoal = AppRules.dailyGoldCap;

  /// Premium plan flag. Default is free; payment is not wired yet.
  bool _isPremium = false;
  /// Light power already granted on [_goldEarnedDay] toward [_goldGoal].
  int _goldEarnedToday = 0;
  /// `dateKey` of the day [_goldEarnedToday] belongs to.
  String? _goldEarnedDay;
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
  @override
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

  @override
  bool get isPremium => _isPremium;

  /// Light power granted today; 0 when the stored day is not today.
  int get lightPowerEarnedToday {
    if (_goldEarnedDay != dateKey(dayClock.today())) return 0;
    return _goldEarnedToday;
  }

  /// Today already reached the daily light power cap, including pending rewards.
  bool get isLightCapReached {
    final earned = lightPowerEarnedToday;
    return earned >= AppRules.dailyGoldCap ||
        earned + unawardedLightPowerToday >= AppRules.dailyGoldCap;
  }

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
        readString(prefs, _prefBackgroundId) ?? BackgroundPalettes.defaultId;
    _islandId = ArtAssets.normalizeIslandId(readString(prefs, _prefIslandId));
    final storedName = readString(prefs, _prefIslandName);
    _islandName = (storedName == null || storedName.isEmpty)
        ? null
        : storedName;
    final storedGold = readInt(prefs, _prefGold) ?? 0;
    _gold = storedGold < 0 ? 0 : storedGold;
    _goldGoal = readInt(prefs, _prefGoldGoal) ?? AppRules.dailyGoldCap;
    _isPremium = readBool(prefs, StorageKeys.isPremium) ?? false;
    final storedEarned = readInt(prefs, StorageKeys.goldEarnedToday) ?? 0;
    _goldEarnedToday = storedEarned < 0 ? 0 : storedEarned;
    _goldEarnedDay = readString(prefs, StorageKeys.goldEarnedDay);
    final stored = readString(prefs, _prefFirstLaunchDay);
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
    loadBattle(prefs);
    loadMyHome(prefs);
    _loaded = true;
    if (renamedItemIds.isNotEmpty) {
      renamedItemIds.forEach((next, old) => copyGoalRecords(old, next));
      await saveGoalRecords();
    }

    notifyListeners();
  }

  @override
  Future<void> awardGold(int amount) async {
    if (amount <= 0) return;
    final todayKey = dateKey(dayClock.today());
    if (_goldEarnedDay != todayKey) {
      _goldEarnedToday = 0;
      _goldEarnedDay = todayKey;
    }
    final granted = (AppRules.dailyGoldCap - _goldEarnedToday).clamp(0, amount);
    _gold += granted;
    _goldEarnedToday += granted;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt(_prefGold, _gold);
    await _prefs!.setInt(StorageKeys.goldEarnedToday, _goldEarnedToday);
    await _prefs!.setString(StorageKeys.goldEarnedDay, todayKey);
  }

  /// Sets the premium flag and persists it under [StorageKeys.isPremium].
  Future<void> setPremium(bool value) async {
    if (_isPremium != value) {
      _isPremium = value;
      notifyListeners();
    }
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(StorageKeys.isPremium, value);
  }

  /// Subtracts [amount] light power and persists. Caller must check the balance.
  @override
  Future<void> spendGold(int amount) async {
    _gold -= amount;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt(_prefGold, _gold);
  }

  /// Deletes the goal bundle [bundleId] together with its items' records and
  /// stopwatch state. Gold stays unchanged. Unknown ids do nothing.
  Future<void> deleteGoalBundle(String bundleId) async {
    final matches = bundles.where((bundle) => bundle.id == bundleId);
    if (matches.isEmpty) return;
    final itemIds = [for (final item in matches.first.items) item.id];
    await deleteBundle(bundleId);
    final stillUsed = {
      for (final bundle in bundles)
        for (final item in bundle.items) item.id,
    };
    await deleteGoalItemData(itemIds.where((id) => !stillUsed.contains(id)));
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
