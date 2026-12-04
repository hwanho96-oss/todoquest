import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../task_card.dart';

/// Temporary "All" page: today's incomplete + completed tasks as [TaskCard]s.
class AllTasksPage extends StatelessWidget {
  const AllTasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tasks = [
      ...state.routineTasksNearestFirst(),
      ...state.completedTasks,
    ];

    return ListView.builder(
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(key: ValueKey(task.id), task: task);
      },
    );
  }
}
