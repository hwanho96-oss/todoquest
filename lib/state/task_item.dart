import '../core/date_key.dart';
import '../core/day_clock.dart';
import '../core/task_recurrence.dart';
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
    this.weekDays = const [],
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

  /// Weekly repeat days (1=Mon … 7=Sun). Empty means [date]'s weekday only.
  final List<int> weekDays;
  final List<String> checklist;

  /// Persisted [TaskTag.id], or null when untagged.
  final String? tagId;

  bool isCompleted;

  /// Once true, un-completing must not reclaim gold.
  bool goldAwarded;

  /// Stored light power for this task. Repeating tasks reroll it on a new day.
  int goldReward;

  /// Display-only subtitle under the time; no editor yet.
  final String? memo;

  /// Whether this task is scheduled on [day] per its repeat rule.
  bool isDueOn(DateTime day, DayClock clock) =>
      occursOn(repeatKind, date, day, clock, weekDays: weekDays);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'scheduledTime': scheduledTime.toIso8601String(),
    'hasTime': hasTime,
    'date': dateKey(date),
    'repeatKind': repeatKind.name,
    'weekDays': weekDays,
    'checklist': checklist,
    'tagId': tagId,
    'isCompleted': isCompleted,
    'goldAwarded': goldAwarded,
    'goldReward': goldReward,
    'memo': memo,
  };

  /// Throws on missing / mistyped required fields; callers drop the list.
  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final scheduled = DateTime.parse(json['scheduledTime'] as String);
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      scheduledTime: scheduled,
      hasTime: json['hasTime'] as bool? ?? true,
      date: parseDateKey(json['date'] as String?) ?? scheduled,
      repeatKind:
          TaskRepeatKind.values.asNameMap()[json['repeatKind']] ??
          TaskRepeatKind.none,
      weekDays: List.unmodifiable([
        for (final d in json['weekDays'] as List? ?? const []) d as int,
      ]),
      checklist: List.unmodifiable([
        for (final c in json['checklist'] as List? ?? const []) c as String,
      ]),
      tagId: json['tagId'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      goldAwarded: json['goldAwarded'] as bool? ?? false,
      goldReward: json['goldReward'] as int? ?? 10,
      memo: json['memo'] as String?,
    );
  }
}
