import '../core/app_rules.dart';
import '../models/task_repeat.dart';
import 'task_item.dart';

/// One localized starter task on [today], seeded only when no list was saved.
List<TaskItem> buildSampleTasks(DateTime today, String title) {
  return [
    TaskItem(
      id: 'sample_1',
      title: title,
      scheduledTime: today.add(const Duration(hours: 7)),
      hasTime: true,
      date: today,
      repeatKind: TaskRepeatKind.daily,
      goldReward: AppRules.pickTaskReward(),
    ),
  ];
}
