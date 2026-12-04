/// Single registry for swappable art paths.
///
/// Widgets must never hard-code `assets/...` strings — always go through here.
abstract final class ArtAssets {
  static const String defaultBackgroundId = 'sky';
  static const String defaultIslandId = 'island';
  static const String defaultCharacterId = 'hero';

  // Const path tokens (safe to reference from other const constructors).
  static const String skyBackgroundPath = 'assets/backgrounds/sky.png';
  static const String defaultIslandPath = 'assets/islands/island.png';
  static const String defaultCharacterPath = 'assets/characters/hero.png';

  /// Full-bleed home / shell background image for [id].
  static String background(String id) {
    if (id == defaultBackgroundId) return skyBackgroundPath;
    return 'assets/backgrounds/$id.png';
  }

  /// Island / stage sprite for [id].
  static String island(String id) {
    if (id == defaultIslandId) return defaultIslandPath;
    return 'assets/islands/$id.png';
  }

  /// Character sprite for [id].
  static String character(String id) {
    if (id == defaultCharacterId) return defaultCharacterPath;
    return 'assets/characters/$id.png';
  }

  /// Character foot / anchor on the island, as fractions of island size (0–1).
  ///
  /// `(0, 0)` is the island's top-left; `(1, 1)` is bottom-right.
  static const Map<String, ArtAnchor> characterAnchorOnIsland = {
    defaultCharacterId: ArtAnchor(x: 0.50, y: 0.32),
  };

  static ArtAnchor characterAnchor(String characterId) {
    return characterAnchorOnIsland[characterId] ??
        const ArtAnchor(x: 0.50, y: 0.35);
  }
}

/// Relative position on another art piece (typically the island).
class ArtAnchor {
  const ArtAnchor({required this.x, required this.y})
      : assert(x >= 0 && x <= 1),
        assert(y >= 0 && y <= 1);

  /// Horizontal fraction of the parent width (0–1).
  final double x;

  /// Vertical fraction of the parent height (0–1).
  final double y;
}
