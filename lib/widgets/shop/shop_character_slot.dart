import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../state/shop_catalog.dart';
import '../../theme/art_assets.dart';
import '../character/character_layers.dart';
import '../character/layered_character.dart';

/// Equipped hero in the shop slot. Follows [AppState] equip changes.
///
/// The app has no gender setting, so the body and fists use the male sheets.
class ShopCharacterSlot extends StatelessWidget {
  const ShopCharacterSlot({super.key});

  ShopItem? _equipped(AppState appState, ShopCategory category) {
    final id = appState.equippedId(category);
    if (id == null) return null;
    return ShopCatalog.byId(id);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final layers = resolveCharacterLayers(
      shadowPath: ArtAssets.heroShadowPath,
      bodySheetPath: ArtAssets.heroMaleIdlePath,
      bottom: _equipped(appState, ShopCategory.bottom),
      top: _equipped(appState, ShopCategory.top),
      weapon: _equipped(appState, ShopCategory.weapon),
    );
    return LayeredCharacter(layers: layers);
  }
}
