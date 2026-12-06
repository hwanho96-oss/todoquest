import '../models/task_repeat.dart';

/// A single todo / routine entry shown on the home task panel.
class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.scheduledTime,
    this.isCompleted = false,
    this.goldAwarded = false,
    this.goldReward = 10,
    this.memo,
    this.hasTime = true,
    DateTime? date,
    this.repeatKind = TaskRepeatKind.none,
    this.checklist = const [],
    this.tagId,
  }) : date = DateTime(
         (date ?? scheduledTime).year,
         (date ?? scheduledTime).month,
         (date ?? scheduledTime).day,
       );

  final String id;
  final String title;

  /// Date + time-of-day. Without a time, the start of [date].
  final DateTime scheduledTime;

  /// Whether the user picked a time-of-day.
  final bool hasTime;

  /// Start date (date only). Repeats are anchored on its weekday / day.
  final DateTime date;

  final TaskRepeatKind repeatKind;
  final List<String> checklist;

  /// Persisted [TaskTag.id], or null when untagged.
  final String? tagId;

  bool isCompleted;

  /// Once true, un-completing must not reclaim gold.
  bool goldAwarded;

  final int goldReward;

  /// Display-only subtitle under the time. Not persisted; no editor yet.
  final String? memo;
}
