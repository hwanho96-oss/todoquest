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
import '../../theme/art_assets.dart';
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

/// Locked weapon shown in the level unlock section.
class LockedWeapon {
  const LockedWeapon(this.id, this.name, this.level, this.price, this.stars);

  final String id;
  final String Function(AppLocalizations l10n) name;
  final int level;
  final int price;
  final int stars;

  String? get assetPath {
    if (id.contains('sword')) return ArtAssets.heroWeaponSwordPath;
    if (id.contains('bow')) return ArtAssets.heroWeaponBowPath;
    return null;
  }
}

List<LockedWeapon> lockedWeapons() => [
  LockedWeapon(
    'weapon_steel_sword',
    (l10n) => l10n.myHomeWeaponShopSteelSword,
    5,
    300,
    1,
  ),
  LockedWeapon(
    'weapon_magic_staff',
    (l10n) => l10n.myHomeWeaponShopMagicStaff,
    8,
    450,
    2,
  ),
  LockedWeapon(
    'weapon_hunter_bow',
    (l10n) => l10n.myHomeWeaponShopHunterBow,
    10,
    600,
    3,
  ),
];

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
      for (final weapon in lockedWeapons())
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
            for (final weapon in locked) _lockedCard(context, l10n, weapon),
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
      assetPath: item.wearSheetPath,
      price: item.price,
      owned: state.isOwned(item.id),
      equipped: state.equippedId(item.category) == item.id,
      level: state.weaponLevel(item.id),
      sale: !state.isOwned(item.id) && item.id == weaponShopSaleId,
      onTap: () => state.isOwned(item.id)
          ? onLevelUp(item.id)
          : showShopItemDetail(context, item),
    );
  }

  Widget _lockedCard(
    BuildContext context,
    AppLocalizations l10n,
    LockedWeapon weapon,
  ) {
    return WeaponShopCard(
      key: ValueKey('weapon_shop_${weapon.id}'),
      name: weapon.name(l10n),
      assetPath: weapon.assetPath,
      price: weapon.price,
      lockedLevel: weapon.level,
      stars: weapon.stars,
      onTap: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.myHomeWeaponShopLocked(weapon.level))),
          );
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
