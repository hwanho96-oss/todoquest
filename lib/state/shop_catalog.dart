import '../core/app_rules.dart';
import '../models/shop_category.dart';
import '../models/shop_item.dart';
import '../theme/art_assets.dart';

/// Fixed shop inventory for the character tab (10 items).
abstract final class ShopCatalog {
  static const List<ShopItem> items = [
    ShopItem(
      id: 'top_white_tee',
      category: ShopCategory.top,
      nameKey: 'shopItemTopWhiteTee',
      price: 30,
    ),
    ShopItem(
      id: 'top_hoodie',
      category: ShopCategory.top,
      nameKey: 'shopItemTopHoodie',
      price: 80,
    ),
    ShopItem(
      id: 'top_armor',
      category: ShopCategory.top,
      nameKey: 'shopItemTopArmor',
      price: 150,
    ),
    ShopItem(
      id: 'bottom_jeans',
      category: ShopCategory.bottom,
      nameKey: 'shopItemBottomJeans',
      price: 30,
    ),
    ShopItem(
      id: 'bottom_skirt',
      category: ShopCategory.bottom,
      nameKey: 'shopItemBottomSkirt',
      price: 80,
    ),
    ShopItem(
      id: 'bottom_armor',
      category: ShopCategory.bottom,
      nameKey: 'shopItemBottomArmor',
      price: 150,
    ),
    ShopItem(
      id: 'weapon_wood_sword',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponWoodSword',
      price: 30,
      wearSheetPath: ArtAssets.heroWeaponSwordPath,
      fistSheetPath: ArtAssets.heroFistSwordMalePath,
    ),
    ShopItem(
      id: 'weapon_bow',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponBow',
      price: 80,
      wearSheetPath: ArtAssets.heroWeaponBowPath,
      fistSheetPath: ArtAssets.heroFistBowMalePath,
    ),
    ShopItem(
      id: 'weapon_staff',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponStaff',
      price: 80,
      bodySheetOverridePath: ArtAssets.heroMaleIdleStaffPath,
    ),
    ShopItem(
      id: 'weapon_knight_sword',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponKnightSword',
      price: 150,
      wearSheetPath: ArtAssets.heroWeaponSwordPath,
      fistSheetPath: ArtAssets.heroFistSwordMalePath,
    ),
  ];

  /// Weapons unlocked by user level. Kept out of [items] so the wardrobe and
  /// character shop lists stay unchanged.
  static final List<ShopItem> levelUnlockWeapons = [
    ShopItem(
      id: 'weapon_steel_sword',
      category: ShopCategory.weapon,
      nameKey: 'myHomeWeaponShopSteelSword',
      price: 300,
      requiredLevel: AppRules.weaponUnlockLevels['weapon_steel_sword']!,
      wearSheetPath: ArtAssets.heroWeaponSwordPath,
      fistSheetPath: ArtAssets.heroFistSwordMalePath,
    ),
    ShopItem(
      id: 'weapon_magic_staff',
      category: ShopCategory.weapon,
      nameKey: 'myHomeWeaponShopMagicStaff',
      price: 450,
      requiredLevel: AppRules.weaponUnlockLevels['weapon_magic_staff']!,
      bodySheetOverridePath: ArtAssets.heroMaleIdleStaffPath,
    ),
    ShopItem(
      id: 'weapon_hunter_bow',
      category: ShopCategory.weapon,
      nameKey: 'myHomeWeaponShopHunterBow',
      price: 600,
      requiredLevel: AppRules.weaponUnlockLevels['weapon_hunter_bow']!,
      wearSheetPath: ArtAssets.heroWeaponBowPath,
      fistSheetPath: ArtAssets.heroFistBowMalePath,
    ),
  ];

  static final Map<String, ShopItem> _byId = {
    for (final item in items) item.id: item,
    for (final item in levelUnlockWeapons) item.id: item,
  };

  /// Catalog entry for [id], or null when unknown.
  static ShopItem? byId(String id) => _byId[id];

  /// Whether [id] exists in the catalog.
  static bool contains(String id) => _byId.containsKey(id);

  /// Items in [category] (catalog order).
  static List<ShopItem> byCategory(ShopCategory category) =>
      items.where((item) => item.category == category).toList(growable: false);
}
