import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../state/task_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass_card.dart';
import 'quest_check.dart';
import 'reward_pill.dart';

/// Cyan-style glass task row: check, title, time/memo, reward pill.
///
/// Reuses [GlassCard], [QuestCheck], and [RewardPill]. No strikethrough on
/// completed titles (matches Figma). Toggle calls [AppState.toggleTaskCompleted].
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.gapFactor = AppSpacing.cardGapCollapsedFactor,
  });

  final TaskItem task;

  /// Bottom gap as a fraction of screen height (collapsed 6px, expanded 16px).
  final double gapFactor;

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final size = MediaQuery.sizeOf(context);
    final completed = task.isCompleted;

    final cardWidth =
        size.width *
        (completed
            ? AppSpacing.cardCompletedWidthFactor
            : AppSpacing.cardWidthFactor);
    final cardHeight =
        size.height *
        (completed
            ? AppSpacing.cardCompletedHeightFactor
            : AppSpacing.cardHeightFactor);
    final checkLeft = size.width * AppSpacing.cardCheckLeftFactor;
    final titleGap = size.width * AppSpacing.cardCheckTitleGapFactor;
    final rewardRight = size.width * AppSpacing.cardRewardRightFactor;
    final listGap = size.height * gapFactor;

    final subColor = completed ? AppColors.white74 : AppColors.subtitle;
    final memo = task.memo;
    final hasMemo = memo != null && memo.isNotEmpty;
    final hasSubtitle = task.hasTime || hasMemo;

    return Padding(
      padding: EdgeInsets.only(bottom: listGap),
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: GestureDetector(
            onTap: () => state.toggleTaskCompleted(task.id),
            child: GlassCard(
              color: completed ? AppColors.cardTeal70 : AppColors.cardTeal20,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              padding: EdgeInsets.only(left: checkLeft, right: rewardRight),
              child: Row(
                children: [
                  QuestCheck(isCompleted: completed),
                  SizedBox(width: titleGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        if (hasSubtitle) ...[
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              children: [
                                if (task.hasTime)
                                  TextSpan(
                                    text: _formatTime(task.scheduledTime),
                                    style: AppTextStyles.cardTime.copyWith(
                                      color: subColor,
                                    ),
                                  ),
                                if (task.hasTime && hasMemo)
                                  TextSpan(
                                    text: '   ',
                                    style: AppTextStyles.cardTime.copyWith(
                                      color: subColor,
                                    ),
                                  ),
                                if (hasMemo)
                                  TextSpan(
                                    text: memo,
                                    style: AppTextStyles.cardMemo.copyWith(
                                      color: subColor,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  RewardPill(amount: task.goldReward, isCompleted: completed),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
