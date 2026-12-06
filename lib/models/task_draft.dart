import 'package:flutter/material.dart';

import 'task_tag.dart';

/// Values collected by the create-task form before they become a task.
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.checklist,
    required this.date,
    this.time,
    required this.repeatDaily,
    this.tag,
  });

  final String title;
  final List<String> checklist;

  /// Calendar date (time-of-day ignored).
  final DateTime date;

  /// Optional time-of-day; null means "not set".
  final TimeOfDay? time;

  final bool repeatDaily;
  final TaskTag? tag;
}
