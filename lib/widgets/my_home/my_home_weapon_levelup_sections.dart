import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/shop_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import 'my_home_weapon_shop_header.dart';

/// Name, rarity, enlarged icon, and level transition.
class WeaponLevelUpShowcase extends StatelessWidget {
  const WeaponLevelUpShowcase({
    super.key,
    required this.name,
    required this.assetPath,
    required this.rare,
    required this.level,
    required this.nextLevel,
    required this.isMax,
  });

  final String name;
  final String? assetPath;
  final bool rare;
  final int level;
  final int nextLevel;
  final bool isMax;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = assetPath == null
        ? Icon(
            Icons.auto_fix_high,
            color: AppColors.myHomeWardrobeAccent,
            size: AppSpacing.myHomeWeaponLevelUpIconSize,
            semanticLabel: name,
          )
        : SafeAssetImage(
            assetPath: assetPath!,
            label: name,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeWardrobeCard,
        borderRadius: BorderRadius.circular(
          AppSpacing.myHomeWardrobeCardRadius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  WeaponShopBadge(
                    label: rare
                        ? l10n.myHomeWeaponLevelUpRare
                        : l10n.myHomeWeaponLevelUpCommon,
                    color: rare
                        ? AppColors.myHomeWeaponShopRed
                        : AppColors.myHomeWardrobeFilterInactive,
                    textColor: AppColors.white,
                  ),
                ],
              ),
            ),
            Container(
              width: AppSpacing.myHomeWeaponLevelUpSpotlightSize,
              height: AppSpacing.myHomeWeaponLevelUpSpotlightSize,
              decoration: const BoxDecoration(
                color: AppColors.myHomeWeaponLevelUpSpotlight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SizedBox(
                width: AppSpacing.myHomeWeaponLevelUpIconSize,
                height: AppSpacing.myHomeWeaponLevelUpIconSize,
                child: icon,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.myHomeWeaponShopLevel(level),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTime.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_downward,
                    color: AppColors.myHomeWardrobeMutedText,
                    size: AppSpacing.myHomeOverlayIconSize,
                  ),
                  WeaponShopBadge(
                    label: isMax
                        ? l10n.myHomeWeaponLevelUpMax
                        : l10n.myHomeWeaponShopLevel(nextLevel),
                    color: AppColors.myHomeWardrobeAccent,
                    textColor: AppColors.myHomeWardrobePanel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cost needed and current light power balance.
class WeaponLevelUpCostRow extends StatelessWidget {
  const WeaponLevelUpCostRow({
    super.key,
    required this.cost,
    required this.gold,
  });

  final int cost;
  final int gold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = AppTextStyles.label.copyWith(color: AppColors.white);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.myHomeWeaponLevelUpRequiredCost(cost, l10n.shopCurrency),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            l10n.myHomeWeaponLevelUpOwned(gold, l10n.shopCurrency),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: style.copyWith(color: AppColors.myHomeWardrobeAccent),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        const SafeAssetImage(
          assetPath: ArtAssets.iconSparkleGold,
          label: 'sparkle',
          width: AppSpacing.myHomeWardrobePriceIconSize,
          height: AppSpacing.myHomeWardrobePriceIconSize,
          filterQuality: FilterQuality.none,
        ),
      ],
    );
  }
}

/// Preview of attack, boss bonus damage, and todo completion bonus.
class WeaponLevelUpStats extends StatelessWidget {
  const WeaponLevelUpStats({
    super.key,
    required this.itemId,
    required this.level,
    required this.nextLevel,
  });

  final String itemId;
  final int level;
  final int nextLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final attack = ShopStore.weaponAttackAt(itemId, level);
    final nextAttack = ShopStore.weaponAttackAt(itemId, nextLevel);
    final boss = ShopStore.weaponBossBonusPercentAt(level);
    final nextBoss = ShopStore.weaponBossBonusPercentAt(nextLevel);
    final todo = ShopStore.weaponTodoBonusAt(level);
    final nextTodo = ShopStore.weaponTodoBonusAt(nextLevel);
    final currency = l10n.shopCurrency;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeWardrobeCard,
        borderRadius: BorderRadius.circular(
          AppSpacing.myHomeWardrobeCardRadius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            _StatRow(
              label: l10n.myHomeWeaponLevelUpAttack,
              value: '$attack → $nextAttack (+${nextAttack - attack})',
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(
                AppSpacing.myHomeWeaponLevelUpBarHeight,
              ),
              child: SizedBox(
                height: AppSpacing.myHomeWeaponLevelUpBarHeight,
                child: LinearProgressIndicator(
                  value: nextAttack == 0 ? 0 : attack / nextAttack,
                  backgroundColor: AppColors.myHomeWeaponLevelUpBarTrack,
                  color: AppColors.myHomeWardrobeAccent,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _StatRow(
              label: l10n.myHomeWeaponLevelUpBossDamage,
              value: '+$boss% → +$nextBoss% (+${nextBoss - boss}%)',
            ),
            const SizedBox(height: AppSpacing.sm),
            _StatRow(
              label: l10n.myHomeWeaponLevelUpTodoBonus,
              value: '+$todo $currency → +$nextTodo $currency',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(
              color: AppColors.myHomeWardrobeMutedText,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTextStyles.label.copyWith(
              color: AppColors.myHomeWardrobeAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
