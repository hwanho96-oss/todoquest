/// Product limits shared by forms and state.
abstract final class AppRules {
  /// Max checklist items per task.
  static const int maxChecklistItems = 10;

  /// How many years ahead a task can be scheduled.
  static const int maxScheduleYears = 5;

  /// Gold granted when a user-created task is completed.
  static const int defaultTaskGold = 10;
}
