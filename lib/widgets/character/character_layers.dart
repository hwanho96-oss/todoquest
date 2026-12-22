import '../../models/shop_item.dart';
import '../../theme/app_spacing.dart';

/// One hero sheet, back-to-front, in source pixels.
class CharacterLayer {
  const CharacterLayer({required this.assetPath, this.sourceTop = 0});

  /// Sprite sheet or single frame. A missing file is skipped by the painter.
  final String assetPath;

  /// Top edge on the 64 canvas. Zero for every layer except the shadow.
  final int sourceTop;
}

/// Frame inside a sheet. A one-frame layer stays on 0; shorter sheets wrap.
int characterSheetFrame(int sharedFrame, int frameCount) {
  if (frameCount <= 1) return 0;
  return sharedFrame % frameCount;
}

/// Draw order: shadow, body, bottom, top, weapon, fist.
///
/// A weapon [ShopItem.bodySheetOverridePath] replaces [bodySheetPath].
/// Null or empty paths are left out.
List<CharacterLayer> resolveCharacterLayers({
  required String? shadowPath,
  required String bodySheetPath,
  ShopItem? bottom,
  ShopItem? top,
  ShopItem? weapon,
}) {
  final override = weapon?.bodySheetOverridePath;
  final body = (override != null && override.isNotEmpty)
      ? override
      : bodySheetPath;
  final layers = <CharacterLayer>[];
  _add(layers, shadowPath, AppSpacing.heroShadowSourceTop);
  _add(layers, body, 0);
  _add(layers, bottom?.wearSheetPath, 0);
  _add(layers, top?.wearSheetPath, 0);
  _add(layers, weapon?.wearSheetPath, 0);
  _add(layers, weapon?.fistSheetPath, 0);
  return layers;
}

void _add(List<CharacterLayer> layers, String? path, int sourceTop) {
  if (path == null || path.isEmpty) return;
  layers.add(CharacterLayer(assetPath: path, sourceTop: sourceTop));
}
