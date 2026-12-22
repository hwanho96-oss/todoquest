import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import '../shop/shop_item_detail_popup.dart';
import '../shop/shop_item_name.dart';
import 'my_home_wardrobe_overlay.dart';

class MyHomeWardrobeHeader extends StatelessWidget {
  const MyHomeWardrobeHeader({
    super.key,
    required this.lightPower,
    required this.onClose,
  });

  final int lightPower;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          const Spacer(),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.myHomeWardrobeCard,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SafeAssetImage(
                      assetPath: ArtAssets.iconSparkleGold,
                      label: 'sparkle',
                      width: AppSpacing.shopItemCardIconSize,
                      height: AppSpacing.shopItemCardIconSize,
                      filterQuality: FilterQuality.none,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        '$lightPower ${l10n.shopCurrency}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.myHomeWardrobeAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Tooltip(
            message: l10n.myHomeWardrobeClose,
            child: GestureDetector(
              key: const ValueKey('my_home_wardrobe_close'),
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.myHomeWardrobeTabInactive,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: AppSpacing.myHomeWardrobeCloseSize,
                  height: AppSpacing.myHomeWardrobeCloseSize,
                  child: Icon(
                    Icons.close,
                    color: AppColors.white,
                    size: AppSpacing.myHomeOverlayIconSize,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MyHomeWardrobeTabs extends StatelessWidget {
  const MyHomeWardrobeTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final MyHomeWardrobeTab selected;
  final ValueChanged<MyHomeWardrobeTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final tab in MyHomeWardrobeTab.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(tab),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tab == selected
                        ? AppColors.myHomeWardrobePanel
                        : AppColors.myHomeWardrobeTabInactive,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppSpacing.myHomeWardrobeTabRadius),
                    ),
                  ),
                  child: SizedBox(
                    height: AppSpacing.myHomeWardrobeTabHeight,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Text(
                          myHomeWardrobeTabLabel(l10n, tab),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              (tab == selected
                                      ? AppTextStyles.shopTabSelected
                                      : AppTextStyles.shopTabUnselected)
                                  .copyWith(
                                    color: tab == selected
                                        ? AppColors.white
                                        : AppColors.myHomeWardrobeMutedText,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        const Spacer(),
      ],
    );
  }
}

class MyHomeWardrobeCard extends StatelessWidget {
  const MyHomeWardrobeCard({
    super.key,
    required this.item,
    required this.owned,
    required this.equipped,
  });

  final ShopItem item;
  final bool owned;
  final bool equipped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSpacing.myHomeWardrobeCardRadius);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showShopItemDetail(context, item),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.myHomeWardrobeCard,
          borderRadius: radius,
          border: Border.all(
            color: equipped
                ? AppColors.myHomeWardrobeAccent
                : AppColors.transparent,
            width: AppSpacing.myHomeWardrobeCardBorderWidth,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              bottom: owned ? 0 : AppSpacing.lg,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Center(
                  child: item.imagePath == null
                      ? Text(
                          shopItemName(l10n, item.nameKey),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.shopItemCardName.copyWith(
                            color: AppColors.white,
                          ),
                        )
                      : SafeAssetImage(
                          assetPath: item.imagePath!,
                          label: shopItemName(l10n, item.nameKey),
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                ),
              ),
            ),
            if (equipped)
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.myHomeWardrobeAccent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Text(
                      l10n.myHomeWardrobeEquipped,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.shopItemCardPrice.copyWith(
                        color: AppColors.myHomeWardrobePanel,
                      ),
                    ),
                  ),
                ),
              ),
            if (!owned)
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.xs,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.myHomeWardrobePricePill,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs / 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SafeAssetImage(
                            assetPath: ArtAssets.iconSparkleGold,
                            label: 'sparkle',
                            width: AppSpacing.myHomeWardrobePriceIconSize,
                            height: AppSpacing.myHomeWardrobePriceIconSize,
                            filterQuality: FilterQuality.none,
                          ),
                          const SizedBox(width: AppSpacing.xs / 2),
                          Flexible(
                            child: Text(
                              '${item.price}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.shopItemCardPrice.copyWith(
                                color: AppColors.white,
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
        ),
      ),
    );
  }
}
