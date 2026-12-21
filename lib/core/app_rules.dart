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

  /// Full HP of beach waves 0, 1, and 2 (skeleton, sidekick, monkey boss).
  static const List<int> beachWaveHp = [3, 5, 8];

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
}
