import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'safe_asset_image.dart';

/// Home top bar: wordmark or custom island name, adventure day + gold on the right.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.palette});

  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;

    final horizontalPad = width * AppSpacing.headerLeftFactor;
    final rowHeight = height * AppSpacing.headerHeightFactor;
    final wordmarkWidth = width * AppSpacing.wordmarkWidthFactor;
    final wordmarkHeight = height * AppSpacing.wordmarkHeightFactor;
    final iconW = width * AppSpacing.headerStatIconWidthFactor;
    final iconH = height * AppSpacing.headerStatIconHeightFactor;
    final groupGap = width * AppSpacing.headerStatGroupGapFactor;
    final labelGap = width * AppSpacing.headerStatLabelGapFactor;
    final goldGap = width * AppSpacing.headerStatGoldGapFactor;
    final goldPad = width * AppSpacing.headerStatGoldPaddingFactor;

    final customName = state.islandName;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
      child: SizedBox(
        height: rowHeight,
        child: Row(
          children: [
            Expanded(
              child: customName == null
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: SafeAssetImage(
                        assetPath: ArtAssets.logoTodoquestWordmark,
                        label: 'wordmark',
                        width: wordmarkWidth,
                        height: wordmarkHeight,
                        fit: BoxFit.contain,
                      ),
                    )
                  : Text(
                      customName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
            ),
            _HeaderStat(
              iconPath: ArtAssets.iconBook,
              iconLabel: 'book',
              text: l10n.adventureDay(state.adventureDay),
              iconWidth: iconW,
              iconHeight: iconH,
              gap: labelGap,
              style: AppTextStyles.headerStat.copyWith(
                color: AppColors.textPurple,
              ),
            ),
            SizedBox(width: groupGap),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: goldPad),
              child: _HeaderStat(
                iconPath: ArtAssets.iconSparkleGold,
                iconLabel: 'gold',
                text: '${state.gold}',
                iconWidth: iconW,
                iconHeight: iconH,
                gap: goldGap,
                style: AppTextStyles.headerStat.copyWith(
                  color: AppColors.textPurple,
                  height: 15.43 / 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.iconPath,
    required this.iconLabel,
    required this.text,
    required this.iconWidth,
    required this.iconHeight,
    required this.gap,
    required this.style,
  });

  final String iconPath;
  final String iconLabel;
  final String text;
  final double iconWidth;
  final double iconHeight;
  final double gap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SafeAssetImage(
          assetPath: iconPath,
          label: iconLabel,
          width: iconWidth,
          height: iconHeight,
          fit: BoxFit.contain,
        ),
        SizedBox(width: gap),
        Text(text, style: style),
      ],
    );
  }
}
