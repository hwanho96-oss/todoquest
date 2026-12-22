/// Analytics event names. Only these constants may be sent.
abstract final class AnalyticsEvents {
  static const String taskCreated = 'task_created';
  static const String taskCompleted = 'task_completed';
  static const String firstTaskCompleted = 'first_task_completed';
  static const String bundleCreated = 'bundle_created';
  static const String goalRecordAdded = 'goal_record_added';
}

/// Parameter keys. Values are enum names, counts, or 0/1 flags only.
abstract final class AnalyticsParams {
  static const String repeatKind = 'repeat_kind';
  static const String weekDayCount = 'week_day_count';
  static const String hasTime = 'has_time';
  static const String checklistCount = 'checklist_count';
  static const String hasTag = 'has_tag';
  static const String goalKind = 'goal_kind';
  static const String itemCount = 'item_count';
  static const String direction = 'direction';
}

/// Fixed string values and screen names used with the events above.
abstract final class AnalyticsValues {
  static const String directionPlus = 'plus';
  static const String directionMinus = 'minus';
  static const String directionTimer = 'timer';

  static const String screenHome = 'home';
  static const String screenCharacter = 'character';
  static const String screenSocial = 'social';
  static const String screenMyHome = 'my_home';
  static const String screenStats = 'stats';
  static const String screenSettings = 'settings';
  static const String screenCreateTask = 'create_task';
  static const String screenCreateBundle = 'create_bundle';

  /// Screen name per bottom-tab index (same order as the shell branches).
  static const List<String> tabScreens = [
    screenHome,
    screenSocial,
    screenStats,
    screenMyHome,
  ];

  /// Boolean as 0 / 1, since Firebase parameters take numbers or strings.
  static int flag(bool value) => value ? 1 : 0;
}
