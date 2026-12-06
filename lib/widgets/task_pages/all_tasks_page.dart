import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../revolver_list.dart';
import 'task_page_notice.dart';

/// Temporary "All" page: today's incomplete + completed tasks as [TaskCard]s.
class AllTasksPage extends StatelessWidget {
  const AllTasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.totalCount == 0) {
      return TaskPageNotice(title: AppLocalizations.of(context).noTasksToday);
    }
    final tasks = [
      ...state.routineTasksNearestFirst(),
      ...state.completedTasks,
    ];

    return RevolverList(tasks: tasks);
  }
}
