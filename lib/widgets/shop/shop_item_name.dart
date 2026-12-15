import '../../l10n/app_localizations.dart';

/// Maps a [ShopItem.nameKey] to the localized display name.
String shopItemName(AppLocalizations l10n, String nameKey) {
  switch (nameKey) {
    case 'shopItemTopWhiteTee':
      return l10n.shopItemTopWhiteTee;
    case 'shopItemTopHoodie':
      return l10n.shopItemTopHoodie;
    case 'shopItemTopArmor':
      return l10n.shopItemTopArmor;
    case 'shopItemBottomJeans':
      return l10n.shopItemBottomJeans;
    case 'shopItemBottomSkirt':
      return l10n.shopItemBottomSkirt;
    case 'shopItemBottomArmor':
      return l10n.shopItemBottomArmor;
    case 'shopItemWeaponWoodSword':
      return l10n.shopItemWeaponWoodSword;
    case 'shopItemWeaponBow':
      return l10n.shopItemWeaponBow;
    case 'shopItemWeaponKnightSword':
      return l10n.shopItemWeaponKnightSword;
    case 'shopItemBgDefaultSky':
      return l10n.shopItemBgDefaultSky;
    case 'shopItemBgClearSky':
      return l10n.shopItemBgClearSky;
    case 'shopItemBgSnowIsland':
      return l10n.shopItemBgSnowIsland;
    case 'shopItemBgJungleIsland':
      return l10n.shopItemBgJungleIsland;
    case 'shopItemBgAutumnIsland':
      return l10n.shopItemBgAutumnIsland;
    default:
      return nameKey;
  }
}
