import 'task_item.dart';

/// Dev-only dummy todos on [today] (not l10n). Replace when real storage lands.
List<TaskItem> buildSampleTasks(DateTime today) {
  return [
    TaskItem(
      id: 'sample_1',
      title: 'Morning stretch', // DEV dummy — not localized
      scheduledTime: today.add(const Duration(hours: 7, minutes: 30)),
      date: today,
      goldReward: 10,
      memo: 'Light warm-up before coffee', // DEV dummy — not localized
    ),
    TaskItem(
      id: 'sample_2',
      title: 'Read 10 pages', // DEV dummy — not localized
      scheduledTime: today.add(const Duration(hours: 12, minutes: 0)),
      date: today,
      goldReward: 15,
      memo: 'Any chapter is fine', // DEV dummy — not localized
    ),
    TaskItem(
      id: 'sample_3',
      title: 'Walk outside', // DEV dummy — not localized
      scheduledTime: today.add(const Duration(hours: 18, minutes: 0)),
      date: today,
      goldReward: 10,
    ),
    TaskItem(
      id: 'sample_4',
      title: 'Plan tomorrow', // DEV dummy — not localized
      scheduledTime: today.add(const Duration(hours: 21, minutes: 30)),
      date: today,
      goldReward: 5,
      memo: 'Three top priorities', // DEV dummy — not localized
    ),
  ];
}
