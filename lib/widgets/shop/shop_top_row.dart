import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';

/// Shop header: title pill on the left, light-power currency pill on the right.
class ShopTopRow extends StatelessWidget {
  const ShopTopRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gold = context.watch<AppState>().gold;
    final width = MediaQuery.sizeOf(context).width;
    final titleMinWidth = width * AppSpacing.shopTitlePillWidthFactor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: titleMinWidth,
            minHeight: AppSpacing.shopTopRowHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.rewardGold,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.shopTitlePillPaddingH,
              ),
              child: SizedBox(
                height: AppSpacing.shopTopRowHeight,
                child: Center(
                  child: Text(
                    l10n.shopTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.shopTitle.copyWith(
                      color: AppColors.textOnGold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cardTeal20,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(
                color: AppColors.white25,
                width: AppSpacing.shopCurrencyPillBorderWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.shopCurrencyPillPaddingLeft,
                right: AppSpacing.shopCurrencyPillPaddingRight,
              ),
              child: SizedBox(
                height: AppSpacing.shopTopRowHeight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SafeAssetImage(
                      assetPath: ArtAssets.iconSparkleGold,
                      label: 'sparkle',
                      width: AppSpacing.shopCoinSize,
                      height: AppSpacing.shopCoinSize,
                      filterQuality: FilterQuality.none,
                    ),
                    const SizedBox(width: AppSpacing.shopCurrencyPillGap),
                    Text(
                      '$gold',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.shopCurrencyValue.copyWith(
                        color: AppColors.rewardGold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.shopCurrencyPillGap),
                    Flexible(
                      child: Text(
                        l10n.shopCurrency,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.shopCurrencyUnit.copyWith(
                          color: AppColors.white74,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
