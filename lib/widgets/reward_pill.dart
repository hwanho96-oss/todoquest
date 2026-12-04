import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Compact `+N` gold reward chip shown on a task row.
///
/// Incomplete: white fill + [AppColors.textOnLight].
/// Completed: [AppColors.rewardGold] fill + [AppColors.textOnGold].
class RewardPill extends StatelessWidget {
  const RewardPill({
    super.key,
    required this.amount,
    required this.isCompleted,
  });

  final int amount;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final background =
        isCompleted ? AppColors.rewardGold : AppColors.white;
    final foreground =
        isCompleted ? AppColors.textOnGold : AppColors.textOnLight;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.rewardPillPaddingLeft,
          AppSpacing.rewardPillPaddingTop,
          AppSpacing.rewardPillPaddingRight,
          AppSpacing.rewardPillPaddingBottom,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SafeAssetImage(
              assetPath: ArtAssets.iconSparkleGold,
              label: 'sparkle',
              width: AppSpacing.rewardPillIconSize,
              height: AppSpacing.rewardPillIconSize,
            ),
            const SizedBox(width: AppSpacing.rewardPillGap),
            Text(
              '+$amount',
              style: AppTextStyles.reward.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
