import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import '../task_card.dart';
import 'task_progress_bar.dart';

/// Expanded task list body. Visual polish is deferred to step 3-12.
class ExpandedTasksBody extends StatelessWidget {
  const ExpandedTasksBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final pending = state.routineTasksNearestFirst();
    final done = state.completedTasks;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todayProgress(state.completedCount, state.totalCount),
            style: AppTextStyles.body.copyWith(color: AppColors.white),
          ),
          const SizedBox(height: AppSpacing.sm),
          TaskProgressBar(
            value: state.totalCount == 0
                ? 0
                : state.completedCount / state.totalCount,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              SafeAssetImage(
                assetPath: ArtAssets.iconSparkleGold,
                label: 'gold',
                width: AppSpacing.headerIconSize,
                height: AppSpacing.headerIconSize,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.goldProgress(state.gold, state.goldGoal),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView(
              children: [
                ...pending.map((task) => TaskCard(task: task)),
                if (done.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.completedSection,
                    style: AppTextStyles.sectionLabel.copyWith(
                      color: AppColors.section,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...done.map((task) => TaskCard(task: task)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
