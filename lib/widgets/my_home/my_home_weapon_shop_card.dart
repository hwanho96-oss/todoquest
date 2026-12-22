import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import 'my_home_weapon_shop_header.dart';

/// One weapon card in the weapon shop grid.
class WeaponShopCard extends StatelessWidget {
  const WeaponShopCard({
    super.key,
    required this.name,
    required this.assetPath,
    required this.price,
    required this.onTap,
    this.owned = false,
    this.equipped = false,
    this.sale = false,
    this.lockedLevel,
    this.stars = 0,
    this.level = 1,
  });

  /// Upgrade level shown on an owned weapon card.
  final int level;

  final String name;
  final String? assetPath;
  final int price;
  final VoidCallback onTap;
  final bool owned;
  final bool equipped;
  final bool sale;
  final int? lockedLevel;
  final int stars;

  bool get _locked => lockedLevel != null;

  int get _shownPrice => sale
      ? (price * (100 - AppSpacing.myHomeWeaponShopSalePercent) / 100).round()
      : price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final image = assetPath == null
        ? Icon(
            Icons.auto_fix_high,
            color: AppColors.myHomeWardrobeAccent,
            size: AppSpacing.myHomeWeaponShopIconSize,
            semanticLabel: name,
          )
        : SafeAssetImage(
            assetPath: assetPath!,
            label: name,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.myHomeWardrobeCard,
          borderRadius: BorderRadius.circular(
            AppSpacing.myHomeWardrobeCardRadius,
          ),
          border: Border.all(
            color: owned
                ? AppColors.myHomeWardrobeAccent
                : AppColors.transparent,
            width: AppSpacing.myHomeWardrobeCardBorderWidth,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              top: AppSpacing.lg,
              bottom: AppSpacing.xl,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: _locked
                            ? AppSpacing.myHomeWeaponShopLockedOpacity
                            : 1,
                        child: Center(child: image),
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.shopItemCardPrice.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (stars > 0)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: Text(
                  List.filled(stars, '★').join(),
                  style: AppTextStyles.shopItemCardPrice.copyWith(
                    color: AppColors.myHomeWardrobeAccent,
                  ),
                ),
              ),
            if (owned)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: WeaponShopBadge(
                  label: l10n.myHomeWardrobeFilterOwned,
                  color: AppColors.myHomeWardrobeAccent,
                  textColor: AppColors.myHomeWardrobePanel,
                ),
              ),
            if (sale)
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: WeaponShopBadge(
                  label: '${AppSpacing.myHomeWeaponShopSalePercent}%',
                  color: AppColors.myHomeWeaponShopRed,
                  textColor: AppColors.white,
                ),
              ),
            if (_locked)
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock,
                      color: AppColors.myHomeWardrobeMutedText,
                      size: AppSpacing.myHomeWardrobePriceIconSize,
                    ),
                    Text(
                      l10n.myHomeWeaponShopLevel(lockedLevel!),
                      maxLines: 1,
                      style: AppTextStyles.shopItemCardPrice.copyWith(
                        color: AppColors.myHomeWardrobeMutedText,
                      ),
                    ),
                  ],
                ),
              ),
            Positioned(
              left: AppSpacing.xs,
              right: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: Center(child: _bottom(l10n)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottom(AppLocalizations l10n) {
    if (owned) {
      final label = equipped
          ? l10n.myHomeWeaponShopOwnedEquipped(level)
          : l10n.myHomeWeaponShopOwnedUpgrade(level);
      return WeaponShopBadge(
        label: label,
        color: AppColors.myHomeWeaponShopGreen,
        textColor: AppColors.white,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeWardrobePricePill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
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
            if (sale)
              Flexible(
                child: Text(
                  '$price',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.shopItemCardPrice.copyWith(
                    color: AppColors.myHomeWardrobeMutedText,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.myHomeWardrobeMutedText,
                  ),
                ),
              ),
            if (sale) const SizedBox(width: AppSpacing.xs / 2),
            Flexible(
              child: Text(
                '$_shownPrice',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.shopItemCardPrice.copyWith(
                  color: sale
                      ? AppColors.myHomeWardrobeAccent
                      : AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
