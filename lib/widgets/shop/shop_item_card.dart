import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import 'shop_item_name.dart';

/// Temporary square shop item card (easy to swap when art is ready).
class ShopItemCard extends StatelessWidget {
  const ShopItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.owned,
    required this.equipped,
  });

  final ShopItem item;
  final VoidCallback onTap;
  final bool owned;
  final bool equipped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = shopItemName(l10n, item.nameKey);
    final borderColor =
        equipped ? AppColors.rewardGold : AppColors.transparent;

    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: AppColors.white12,
        borderRadius: BorderRadius.circular(AppSpacing.shopItemCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AppSpacing.shopItemCardRadius),
              border: Border.all(
                color: borderColor,
                width: AppSpacing.shopItemCardBorderWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.shopItemCardName.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _StatusOrPrice(
                    owned: owned,
                    equipped: equipped,
                    price: item.price,
                    ownedLabel: l10n.shopBadgeOwned,
                    equippedLabel: l10n.shopBadgeEquipped,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusOrPrice extends StatelessWidget {
  const _StatusOrPrice({
    required this.owned,
    required this.equipped,
    required this.price,
    required this.ownedLabel,
    required this.equippedLabel,
  });

  final bool owned;
  final bool equipped;
  final int price;
  final String ownedLabel;
  final String equippedLabel;

  @override
  Widget build(BuildContext context) {
    if (equipped) {
      return Text(
        equippedLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.shopItemCardPrice.copyWith(
          color: AppColors.rewardGold,
        ),
      );
    }
    if (owned) {
      return Text(
        ownedLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.shopItemCardPrice.copyWith(
          color: AppColors.white90,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SafeAssetImage(
          assetPath: ArtAssets.iconSparkleGold,
          label: 'sparkle',
          width: AppSpacing.shopItemCardIconSize,
          height: AppSpacing.shopItemCardIconSize,
          filterQuality: FilterQuality.none,
        ),
        const SizedBox(width: AppSpacing.shopItemCardPriceGap),
        Flexible(
          child: Text(
            '$price',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.shopItemCardPrice.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}
