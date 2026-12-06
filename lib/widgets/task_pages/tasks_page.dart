import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../revolver_list.dart';
import 'task_page_notice.dart';

/// "Tasks" page: incomplete only, nearest scheduled time first.
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);

    if (state.totalCount == 0) {
      return TaskPageNotice(title: l10n.noTasksToday);
    }
    final tasks = state.routineTasksNearestFirst();
    if (tasks.isEmpty) {
      return TaskPageNotice(title: l10n.allTasksDone);
    }
    return RevolverList(tasks: tasks);
  }
}
