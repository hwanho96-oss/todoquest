import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../state/task_item.dart';
import '../theme/app_spacing.dart';
import 'swipe_delete_item.dart';

/// Left-swipe delete wrapper used only by the expanded task sheet.
///
/// The task bar follows a leftward drag and reveals a delete X on the right.
/// Releasing at or past [AppSpacing.swipeDeleteThresholdRatio] slides the bar
/// away and removes the task. A shorter drag, or a drag returned below that
/// threshold, snaps back without deleting.
class SwipeDeleteTask extends StatelessWidget {
  const SwipeDeleteTask({super.key, required this.task, required this.child});

  final TaskItem task;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SwipeDeleteItem(
      cardWidthFactor: task.isCompleted
          ? AppSpacing.cardCompletedWidthFactor
          : AppSpacing.cardWidthFactor,
      onDelete: () => context.read<AppState>().deleteTask(task.id),
      child: child,
    );
  }
}
