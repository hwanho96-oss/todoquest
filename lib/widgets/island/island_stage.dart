import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'home_hero.dart';
import 'island_art.dart';

/// One island at 2× (400×400) with the hero standing on its foot point.
///
/// Draw order: island loop, island layers, hero. Frame 0 only for now.
class IslandStage extends StatelessWidget {
  const IslandStage({super.key, required this.islandId});

  final String islandId;

  @override
  Widget build(BuildContext context) {
    final id = ArtAssets.normalizeIslandId(islandId);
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
          Positioned.fill(child: IslandArt(islandId: id)),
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
