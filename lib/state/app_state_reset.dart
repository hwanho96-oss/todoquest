part of 'app_state.dart';

/// Preference access and full data reset for [AppState].
extension AppStateReset on AppState {
  /// Clears SharedPreferences and restores tasks, goals, island battles,
  /// shop, My Home and settings to their first-launch state.
  Future<void> resetAllData() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.clear();

    _backgroundId = BackgroundPalettes.defaultId;
    _islandId = ArtAssets.defaultIslandId;
    _islandName = null;
    _gold = 0;
    _goldGoal = AppRules.dailyGoldCap;
    _isPremium = false;
    _goldEarnedToday = 0;
    _goldEarnedDay = null;
    _firstLaunchDay = dayClock.today();
    _homeTasksExpanded = false;
    _islandSelecting = false;
    _islandSelectPreviewId = ArtAssets.defaultIslandId;
    await prefs.setString(
      _prefFirstLaunchDay,
      _firstLaunchDay!.toIso8601String(),
    );

    resetTasksToInitial();
    loadBundles(prefs);
    resetGoalRecordsToInitial();
    loadShop(prefs);
    resetBattleToInitial();
    loadMyHome(prefs);
    loadSettings(prefs);
    resetLevelToInitial();
    notifyListeners();
  }
}
