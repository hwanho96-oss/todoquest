import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'task_progress_bar.dart';

/// "Analysis" page: today's progress summary (unchanged content).
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final progress = state.totalCount == 0
        ? 0.0
        : state.completedCount / state.totalCount;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        Text(
          l10n.todayProgress(state.completedCount, state.totalCount),
          style: AppTextStyles.body.copyWith(color: AppColors.white),
        ),
        const SizedBox(height: AppSpacing.md),
        TaskProgressBar(value: progress),
      ],
    );
  }
}
