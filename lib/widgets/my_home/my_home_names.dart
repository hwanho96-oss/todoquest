import '../../l10n/app_localizations.dart';
import '../../models/my_home_furniture.dart';

/// Localized furniture label for catalog [id].
String myHomeFurnitureName(AppLocalizations l10n, String id) {
  switch (id) {
    case MyHomeFurniture.sofaId:
      return l10n.myHomeFurnitureSofa;
    case MyHomeFurniture.tvId:
      return l10n.myHomeFurnitureTv;
    case MyHomeFurniture.plantId:
      return l10n.myHomeFurniturePlant;
    case MyHomeFurniture.wardrobeId:
      return l10n.myHomeFurnitureWardrobe;
    case MyHomeFurniture.lampId:
      return l10n.myHomeFurnitureLamp;
    case MyHomeFurniture.weaponRackId:
      return l10n.myHomeFurnitureWeaponRack;
    default:
      return l10n.myHomeFurnitureChair;
  }
}

/// Localized room theme name for [id].
String myHomeThemeName(AppLocalizations l10n, String id) {
  switch (id) {
    case MyHomeFurniture.oceanBreeze:
      return l10n.myHomeThemeOceanBreeze;
    case MyHomeFurniture.forestCabin:
      return l10n.myHomeThemeForestCabin;
    default:
      return l10n.myHomeThemeWarmWood;
  }
}
