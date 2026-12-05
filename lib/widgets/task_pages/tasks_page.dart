import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../notice_card.dart';
import '../revolver_list.dart';

/// "Tasks" page: incomplete only, nearest scheduled time first.
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tasks = state.routineTasksNearestFirst();
    final l10n = AppLocalizations.of(context);

    if (tasks.isEmpty) {
      final size = MediaQuery.sizeOf(context);
      return ListView(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: size.width * AppSpacing.cardWidthFactor,
              height: size.height * AppSpacing.cardHeightFactor,
              child: NoticeCard(title: l10n.allTasksDone),
            ),
          ),
        ],
      );
    }

    return RevolverList(tasks: tasks);
  }
}