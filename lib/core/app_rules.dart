import 'dart:math';

/// Product limits shared by forms and state.
abstract final class AppRules {
  /// Max checklist items per task.
  static const int maxChecklistItems = 10;

  /// How many years ahead a task can be scheduled.
  static const int maxScheduleYears = 5;

  /// Max light power that can be earned in one quest-day.
  static const int dailyGoldCap = 200;

  /// Light power amounts a task can be assigned when it is created.
  static const List<int> taskRewardOptions = [5, 10, 15, 20];

  /// Max tasks on today's list for the free plan.
  static const int freeTaskLimit = 10;

  /// Max goal bundles for the free plan.
  static const int freeBundleLimit = 3;

  /// Picks one of [taskRewardOptions] for a task's stored reward.
  static int pickTaskReward() {
    final index = Random().nextInt(taskRewardOptions.length);
    return taskRewardOptions[index];
  }

  /// Full HP of episodes 1–6 on each island. Episode 6 is the island boss.
  static const Map<String, List<int>> islandEpisodeHp = {
    'beach': [3, 4, 5, 6, 7, 8],
    'green': [5, 6, 7, 8, 10, 12],
    'volcano': [7, 9, 11, 13, 15, 18],
    'snow': [10, 12, 15, 18, 21, 25],
  };

  /// HP removed from the current monster for each completed task.
  static const int battleDamagePerTask = 1;

  /// Max goal items per goal bundle.
  static const int maxBundleItems = 8;

  /// Max digits for goal target / step inputs (keeps values in int range).
  static const int maxGoalDigits = 9;

  /// First day of a goal week (weekly totals run this day … 6 days later).
  static const int weekStartsOn = DateTime.monday;

  /// Months before / after today the stats calendar can browse.
  static const int statsMonthRange = 24;

  // --- User level and XP balance. Change these numbers to tune difficulty. ---

  /// Scales XP needed to level up. 0.5 is twice as easy, 1.5 is 1.5x harder.
  static const double xpDifficultyMultiplier = 1.0;

  /// XP granted for one task completion that awards its reward.
  static const int xpPerTaskCompletion = 20;

  /// Bonus XP granted when an episode boss is defeated.
  static const int xpPerBossClear = 80;

  /// Base XP needed to go from Lv.1 to Lv.2.
  static const int xpBaseForLevel2 = 100;

  /// Extra XP needed for each level after the first level-up.
  static const int xpStepPerLevel = 50;

  /// Highest user level.
  static const int maxUserLevel = 99;

  /// XP needed to advance from [currentLevel] to the next level.
  static int xpRequiredForLevelUp(int currentLevel) {
    final base = xpBaseForLevel2 + (currentLevel - 1) * xpStepPerLevel;
    return (base * xpDifficultyMultiplier).round().clamp(10, 999999);
  }

  /// User level required before each level-unlock weapon can be bought.
  static const Map<String, int> weaponUnlockLevels = {
    'weapon_steel_sword': 5,
    'weapon_magic_staff': 8,
    'weapon_hunter_bow': 10,
  };
}
