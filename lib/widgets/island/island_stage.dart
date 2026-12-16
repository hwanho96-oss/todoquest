import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'home_hero.dart';
import 'island_art.dart';

/// One island at 2× (400×400) with the hero standing on its foot point.
///
/// Draw order: island loop, island layers, event layer, hero.
class IslandStage extends StatefulWidget {
  const IslandStage({super.key, required this.islandId});

  final String islandId;

  @override
  State<IslandStage> createState() => _IslandStageState();
}

class _IslandStageState extends State<IslandStage> {
  /// Keeps the island's clock and timers alive across parent rebuilds (for
  /// example when the hero's outfit changes). Renewed only for a new island.
  GlobalKey _artKey = GlobalKey();

  @override
  void didUpdateWidget(IslandStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = ArtAssets.normalizeIslandId(oldWidget.islandId);
    if (before != ArtAssets.normalizeIslandId(widget.islandId)) {
      _artKey = GlobalKey();
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = ArtAssets.normalizeIslandId(widget.islandId);
    final foot = AppSpacing.islandHeroFeet[id]!;
    const scale = AppSpacing.islandPixelScale;
    // Hero is a 64 canvas whose bottom-center area holds the feet.
    const heroSize = (AppSpacing.heroFrameSize * scale) * 1.0;
    return SizedBox(
      width: AppSpacing.islandStageSize,
      height: AppSpacing.islandStageSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IslandArt(key: _artKey, islandId: id),
          ),
          Positioned(
            left: (foot.dx - AppSpacing.islandHeroFootInCanvasX) * scale,
            top: (foot.dy - AppSpacing.islandHeroFootInCanvasY) * scale,
            width: heroSize,
            height: heroSize,
            child: const HomeHero(scale: scale),
          ),
        ],
      ),
    );
  }
}
