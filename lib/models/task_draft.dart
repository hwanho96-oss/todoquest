import 'package:flutter/material.dart';

import 'task_repeat.dart';
import 'task_tag.dart';

/// Values collected by the create-task form before they become a task.
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.checklist,
    required this.date,
    this.time,
    this.repeatKind = TaskRepeatKind.none,
    this.weekDays = const [],
    this.tag,
  });

  final String title;
  final List<String> checklist;

  /// Calendar date (time-of-day ignored).
  final DateTime date;

  /// Optional time-of-day; null means "not set".
  final TimeOfDay? time;

  final TaskRepeatKind repeatKind;

  /// Weekly repeat days, [DateTime.weekday] values (1=Mon … 7=Sun).
  final List<int> weekDays;
  final TaskTag? tag;
}
