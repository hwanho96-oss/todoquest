import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Compact chapter progress toast for the home island scene (visual only).
class ChapterPill extends StatelessWidget {
  const ChapterPill({
    super.key,
    required this.chapterNumber,
    required this.title,
    required this.subtitle,
  });

  final int chapterNumber;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.toastBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.chapterPaddingLeft,
          AppSpacing.chapterPaddingTop,
          AppSpacing.chapterPaddingRight,
          AppSpacing.chapterPaddingBottom,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SafeAssetImage(
                assetPath: ArtAssets.chapterIcon(chapterNumber),
                label: 'chapter_$chapterNumber',
                width: AppSpacing.md + AppSpacing.xs / 2,
                height: AppSpacing.md + AppSpacing.xs * 0.7,
              ),
              const SizedBox(width: AppSpacing.chapterGap),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: title,
                      style: AppTextStyles.chapterTitle.copyWith(
                        color: AppColors.goldHi,
                      ),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(
                      text: subtitle,
                      style: AppTextStyles.chapterSub.copyWith(
                        color: AppColors.white85,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
