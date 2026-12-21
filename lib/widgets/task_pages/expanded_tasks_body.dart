import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import '../swipe_delete_task.dart';
import '../task_card.dart';
import 'expanded_goal_bundles.dart';
import 'task_progress_bar.dart';

/// Fullscreen task sheet body: progress header + incomplete / completed lists.
class ExpandedTasksBody extends StatelessWidget {
  const ExpandedTasksBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final size = MediaQuery.sizeOf(context);
    final pending = state.routineTasksNearestFirst();
    final done = state.completedTasks;

    final horizontalPad = size.width * AppSpacing.sheetContentLeftFactor;
    final topPad = size.height * AppSpacing.sheetProgressTopSafeFactor;
    final cardGap = size.height * AppSpacing.cardGapExpandedFactor;
    final iconW = size.width * AppSpacing.sheetGoldPillIconWidthFactor;
    final iconH = size.height * AppSpacing.sheetGoldPillIconHeightFactor;
    final progress = state.totalCount == 0
        ? 0.0
        : state.completedCount / state.totalCount;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        topPad,
        horizontalPad,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.todayProgress(state.completedCount, state.totalCount),
                  style: AppTextStyles.todayProgress.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.pillWhite,
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusGoldPill,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sheetGoldPillPaddingH,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SafeAssetImage(
                        assetPath: ArtAssets.iconSparkleGold,
                        label: 'gold',
                        width: iconW,
                        height: iconH,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: AppSpacing.sheetGoldPillGap),
                      Text(
                        l10n.goldProgress(state.gold, state.goldGoal),
                        style: AppTextStyles.goldPill.copyWith(
                          color: AppColors.textPurple,
                          height: 16 / 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sheetProgressBarGap),
          TaskProgressBar(value: progress),
          SizedBox(height: cardGap),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: ListView(
                padding: EdgeInsets.zero,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                children: [
                  ...pending.map(
                    (task) => SwipeDeleteTask(
                      key: ValueKey<String>('swipe_${task.id}'),
                      task: task,
                      child: TaskCard(
                        task: task,
                        gapFactor: AppSpacing.cardGapExpandedFactor,
                      ),
                    ),
                  ),
                  if (done.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.only(bottom: cardGap),
                      child: Row(
                        children: [
                          Text(
                            l10n.completedSectionCount(done.length),
                            style: AppTextStyles.sectionLabel.copyWith(
                              color: AppColors.section,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sheetSectionGap),
                          const Expanded(
                            child: ColoredBox(
                              color: AppColors.sectionLine,
                              child: SizedBox(height: 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...done.map(
                      (task) => SwipeDeleteTask(
                        key: ValueKey<String>('swipe_${task.id}'),
                        task: task,
                        child: TaskCard(
                          task: task,
                          gapFactor: AppSpacing.cardGapExpandedFactor,
                        ),
                      ),
                    ),
                  ],
                  const ExpandedGoalBundles(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
