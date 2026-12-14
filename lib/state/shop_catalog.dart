import '../models/shop_category.dart';
import '../models/shop_item.dart';

/// Fixed shop inventory for the character tab (14 items).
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
    ),
    ShopItem(
      id: 'weapon_bow',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponBow',
      price: 80,
    ),
    ShopItem(
      id: 'weapon_knight_sword',
      category: ShopCategory.weapon,
      nameKey: 'shopItemWeaponKnightSword',
      price: 150,
    ),
    ShopItem(
      id: 'bg_default_sky',
      category: ShopCategory.background,
      nameKey: 'shopItemBgDefaultSky',
      price: 30,
    ),
    ShopItem(
      id: 'bg_clear_sky',
      category: ShopCategory.background,
      nameKey: 'shopItemBgClearSky',
      price: 80,
    ),
    ShopItem(
      id: 'bg_snow_island',
      category: ShopCategory.background,
      nameKey: 'shopItemBgSnowIsland',
      price: 150,
    ),
    ShopItem(
      id: 'bg_jungle_island',
      category: ShopCategory.background,
      nameKey: 'shopItemBgJungleIsland',
      price: 200,
    ),
    ShopItem(
      id: 'bg_autumn_island',
      category: ShopCategory.background,
      nameKey: 'shopItemBgAutumnIsland',
      price: 250,
    ),
  ];

  static final Map<String, ShopItem> _byId = {
    for (final item in items) item.id: item,
  };

  /// Catalog entry for [id], or null when unknown.
  static ShopItem? byId(String id) => _byId[id];

  /// Whether [id] exists in the catalog.
  static bool contains(String id) => _byId.containsKey(id);

  /// Items in [category] (catalog order).
  static List<ShopItem> byCategory(ShopCategory category) =>
      items.where((item) => item.category == category).toList(growable: false);
}
