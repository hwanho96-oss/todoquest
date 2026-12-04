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
  });

  final String id;
  final String title;

  /// Wall-clock time used for "nearest first" sorting on the routine page.
  final DateTime scheduledTime;

  bool isCompleted;

  /// Once true, un-completing must not reclaim gold.
  bool goldAwarded;

  final int goldReward;

  /// Display-only subtitle under the time. Not persisted; no editor yet.
  final String? memo;
}
