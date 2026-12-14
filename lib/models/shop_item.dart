import 'shop_category.dart';

/// One purchasable shop entry. [nameKey] is an arb getter name (e.g. shopItemTopWhiteTee).
class ShopItem {
  const ShopItem({
    required this.id,
    required this.category,
    required this.nameKey,
    required this.price,
    this.imagePath,
  });

  final String id;
  final ShopCategory category;

  /// Localization key name under AppLocalizations (not a display string).
  final String nameKey;

  /// Price in light power ([AppState.gold]).
  final int price;

  /// Optional art path; null until assets are wired.
  final String? imagePath;
}

/// Result of [ShopStore.buyItem].
enum ShopBuyResult {
  success,
  alreadyOwned,
  notEnoughLight,
}
