import 'shop_category.dart';

/// One purchasable shop entry. [nameKey] is an arb getter name (e.g. shopItemTopWhiteTee).
class ShopItem {
  const ShopItem({
    required this.id,
    required this.category,
    required this.nameKey,
    required this.price,
    this.imagePath,
    this.wearSheetPath,
    this.fistSheetPath,
    this.bodySheetOverridePath,
    this.requiredLevel = 1,
  });

  /// User level required to buy this item.
  final int requiredLevel;

  final String id;
  final ShopCategory category;

  /// Localization key name under AppLocalizations (not a display string).
  final String nameKey;

  /// Price in light power ([AppState.gold]).
  final int price;

  /// Optional card art path; null until a shop illustration is wired.
  final String? imagePath;

  /// This item's own preview layer (top, bottom, or weapon). Null skips it.
  final String? wearSheetPath;

  /// Weapon grip drawn above [wearSheetPath]. Null on clothes.
  final String? fistSheetPath;

  /// Replaces the hero body sheet while this weapon is equipped.
  ///
  /// Used later for a raised-arm staff body. Null keeps the default body.
  final String? bodySheetOverridePath;
}

/// Result of [ShopStore.buyItem].
enum ShopBuyResult { success, alreadyOwned, notEnoughLight, levelLocked }

/// Result of [ShopStore.upgradeWeapon].
enum WeaponUpgradeResult { success, notEnoughLight, maxLevel, notOwned }
