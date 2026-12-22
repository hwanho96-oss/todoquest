import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../state/shop_catalog.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../shop/shop_item_detail_popup.dart';
import '../shop/shop_item_name.dart';
import 'my_home_weapon_shop_card.dart';
import 'my_home_weapon_shop_header.dart';

enum WeaponShopFilter { all, sword, bow, staff, sale }

enum WeaponShopMode { shop, owned }

/// Id of the weapon offered at a discount in today's deals.
const String weaponShopSaleId = 'weapon_bow';

/// Weapon type used by the category tabs.
WeaponShopFilter weaponShopKind(String id) {
  if (id.contains('bow')) return WeaponShopFilter.bow;
  if (id.contains('staff')) return WeaponShopFilter.staff;
  return WeaponShopFilter.sword;
}

bool weaponShopMatches(WeaponShopFilter filter, String id) {
  if (filter == WeaponShopFilter.all) return true;
  if (filter == WeaponShopFilter.sale) return id == weaponShopSaleId;
  return weaponShopKind(id) == filter;
}

String weaponShopFilterLabel(AppLocalizations l10n, WeaponShopFilter filter) {
  return switch (filter) {
    WeaponShopFilter.all => l10n.myHomeWardrobeFilterAll,
    WeaponShopFilter.sword => l10n.myHomeWeaponShopSword,
    WeaponShopFilter.bow => l10n.myHomeWeaponShopBow,
    WeaponShopFilter.staff => l10n.myHomeWeaponShopStaff,
    WeaponShopFilter.sale => l10n.myHomeWeaponShopSale,
  };
}

/// Discounted price of the sale weapon, matching the price shown on its card.
int weaponShopSalePrice(int price) =>
    (price * (100 - AppSpacing.myHomeWeaponShopSalePercent) / 100).round();

/// Star count shown on a level-unlock weapon card.
int weaponShopStars(String id) => switch (id) {
  'weapon_steel_sword' => 1,
  'weapon_magic_staff' => 2,
  'weapon_hunter_bow' => 3,
  _ => 0,
};

/// Today's deals and level unlock weapons.
class WeaponShopBody extends StatelessWidget {
  const WeaponShopBody({
    super.key,
    required this.filter,
    required this.mode,
    required this.countdown,
    required this.onLevelUp,
  });

  final WeaponShopFilter filter;
  final WeaponShopMode mode;
  final String countdown;

  /// Opens the level-up screen for an owned weapon.
  final ValueChanged<String> onLevelUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final deals = [
      for (final item in ShopCatalog.byCategory(ShopCategory.weapon))
        if (weaponShopMatches(filter, item.id) &&
            (mode == WeaponShopMode.shop || state.isOwned(item.id)))
          item,
    ];
    final locked = [
      for (final weapon in ShopCatalog.levelUnlockWeapons)
        if (mode == WeaponShopMode.shop &&
            filter != WeaponShopFilter.sale &&
            weaponShopMatches(filter, weapon.id))
          weapon,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: WeaponShopBadge(
                label: l10n.myHomeWeaponShopTodayDeals,
                color: AppColors.myHomeWeaponShopRed,
                textColor: AppColors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                countdown,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _grid([
          for (final item in deals) _dealCard(context, l10n, state, item),
          if (mode == WeaponShopMode.owned)
            for (final item in ShopCatalog.levelUnlockWeapons)
              if (state.isOwned(item.id) && weaponShopMatches(filter, item.id))
                _dealCard(context, l10n, state, item),
        ]),
        if (locked.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.myHomeWardrobePricePill,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                l10n.myHomeWeaponShopLevelUnlock,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(color: AppColors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _grid([
            for (final weapon in locked)
              _levelWeaponCard(context, l10n, state, weapon),
          ]),
        ],
      ],
    );
  }

  Widget _dealCard(
    BuildContext context,
    AppLocalizations l10n,
    AppState state,
    ShopItem item,
  ) {
    return WeaponShopCard(
      key: ValueKey('weapon_shop_${item.id}'),
      name: shopItemName(l10n, item.nameKey),
      assetPath: item.wearSheetPath ?? item.bodySheetOverridePath,
      price: item.price,
      owned: state.isOwned(item.id),
      equipped: state.equippedId(item.category) == item.id,
      level: state.weaponLevel(item.id),
      sale: !state.isOwned(item.id) && item.id == weaponShopSaleId,
      onTap: () => state.isOwned(item.id)
          ? onLevelUp(item.id)
          : showShopItemDetail(
              context,
              item,
              overridePrice: item.id == weaponShopSaleId
                  ? weaponShopSalePrice(item.price)
                  : null,
            ),
    );
  }

  Widget _levelWeaponCard(
    BuildContext context,
    AppLocalizations l10n,
    AppState state,
    ShopItem weapon,
  ) {
    final locked = state.userLevel < weapon.requiredLevel;
    final owned = state.isOwned(weapon.id);
    return WeaponShopCard(
      key: ValueKey('weapon_shop_${weapon.id}'),
      name: shopItemName(l10n, weapon.nameKey),
      assetPath: weapon.wearSheetPath ?? weapon.bodySheetOverridePath,
      price: weapon.price,
      lockedLevel: locked ? weapon.requiredLevel : null,
      stars: owned ? 0 : weaponShopStars(weapon.id),
      owned: owned,
      equipped: state.equippedId(weapon.category) == weapon.id,
      level: state.weaponLevel(weapon.id),
      onTap: () {
        if (locked && !owned) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  l10n.myHomeWeaponShopLocked(weapon.requiredLevel),
                ),
              ),
            );
          return;
        }
        if (owned) {
          onLevelUp(weapon.id);
          return;
        }
        showShopItemDetail(context, weapon);
      },
    );
  }

  Widget _grid(List<Widget> children) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: AppSpacing.myHomeWeaponShopGridColumns,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      padding: EdgeInsets.zero,
      childAspectRatio: AppSpacing.myHomeWeaponShopCardAspect,
      children: children,
    );
  }
}
