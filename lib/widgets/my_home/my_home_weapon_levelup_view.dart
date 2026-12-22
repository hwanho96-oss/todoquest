import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../state/shop_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../shop/shop_item_name.dart';
import 'my_home_weapon_levelup_sections.dart';

/// Weapon level-up screen shown inside the weapon shop awning window.
class WeaponLevelUpView extends StatelessWidget {
  const WeaponLevelUpView({
    super.key,
    required this.item,
    required this.onBack,
  });

  final ShopItem item;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final level = state.weaponLevel(item.id);
    final isMax = level >= ShopStore.maxWeaponLevel;
    final nextLevel = isMax ? level : level + 1;
    final cost = ShopStore.weaponUpgradeCost(item.id, level);
    final enough = state.gold >= cost;
    final canUpgrade = !isMax && enough;
    final equipped = state.equippedId(ShopCategory.weapon) == item.id;

    return Column(
      key: const ValueKey('my_home_weapon_levelup'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WeaponLevelUpTopBar(onBack: onBack),
        const SizedBox(height: AppSpacing.md),
        WeaponLevelUpShowcase(
          name: shopItemName(l10n, item.nameKey),
          assetPath: item.wearSheetPath,
          rare: ShopStore.weaponIsRare(item.id),
          level: level,
          nextLevel: nextLevel,
          isMax: isMax,
        ),
        const SizedBox(height: AppSpacing.md),
        WeaponLevelUpStats(itemId: item.id, level: level, nextLevel: nextLevel),
        const SizedBox(height: AppSpacing.md),
        WeaponLevelUpCostRow(cost: isMax ? 0 : cost, gold: state.gold),
        const SizedBox(height: AppSpacing.sm),
        GestureDetector(
          key: const ValueKey('my_home_weapon_levelup_button'),
          behavior: HitTestBehavior.opaque,
          onTap: canUpgrade ? () => state.upgradeWeapon(item.id) : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: canUpgrade
                  ? AppColors.myHomeWardrobeAccent
                  : AppColors.myHomeWeaponLevelUpDisabled,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            ),
            child: SizedBox(
              height: AppSpacing.myHomeWeaponLevelUpButtonHeight,
              child: Center(
                child: Text(
                  isMax
                      ? l10n.myHomeWeaponLevelUpMaxLevel
                      : l10n.myHomeWeaponLevelUpAction(cost),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTime.copyWith(
                    color: canUpgrade
                        ? AppColors.myHomeWardrobePanel
                        : AppColors.myHomeWardrobeMutedText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!isMax && !enough) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.shopNotEnoughLight,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(
              color: AppColors.myHomeWeaponShopRed,
            ),
          ),
        ],
        TextButton(
          key: const ValueKey('my_home_weapon_levelup_equip'),
          onPressed: () => equipped
              ? state.unequip(ShopCategory.weapon)
              : state.equipItem(item.id),
          child: Text(
            equipped ? l10n.shopUnequip : l10n.myHomeWeaponLevelUpEquip,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(
              color: AppColors.myHomeWardrobeAccent,
            ),
          ),
        ),
      ],
    );
  }
}

/// Back pill and centered title of the weapon level-up screen.
class WeaponLevelUpTopBar extends StatelessWidget {
  const WeaponLevelUpTopBar({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              key: const ValueKey('my_home_weapon_levelup_back'),
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.myHomeWardrobeFilterInactive,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    l10n.myHomeWeaponLevelUpBack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(color: AppColors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            l10n.myHomeWeaponLevelUpTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.shopTabSelected.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}
