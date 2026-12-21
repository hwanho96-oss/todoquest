import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'attack_vfx.dart';
import 'hero_attack_controller.dart';
import 'sprite_sheet_frame.dart';

/// The attacking hero: the ground shadow stays, and the attack composite
/// sheet replaces the body, weapon, and fist layers.
class HeroAttackHero extends StatelessWidget {
  const HeroAttackHero({
    super.key,
    required this.controller,
    required this.scale,
  });

  final HeroAttackController controller;

  /// Integer multiplier from source pixels to logical pixels.
  final int scale;

  @override
  Widget build(BuildContext context) {
    final canvas = (AppSpacing.heroFrameSize * scale).toDouble();
    final sheet = HeroAttackController.attackSheet(controller.weapon);
    final frame = controller.frameIndex;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: (AppSpacing.heroShadowSourceTop * scale).toDouble(),
          width: canvas,
          child: Image.asset(
            ArtAssets.heroShadowPath,
            width: canvas,
            filterQuality: FilterQuality.none,
            fit: BoxFit.fitWidth,
          ),
        ),
        Positioned(
          key: ValueKey('hero-attack-sheet:$sheet:$frame'),
          left: 0,
          top: 0,
          width: canvas,
          height: canvas,
          child: SpriteSheetFrame(
            assetPath: sheet,
            frame: frame,
            frameCount: AppSpacing.heroAttackFrameCount,
            frameWidth: AppSpacing.heroFrameSize,
            frameHeight: AppSpacing.heroFrameSize,
            scale: scale,
          ),
        ),
        Positioned.fill(
          child: AttackVfx(controller: controller, scale: scale),
        ),
      ],
    );
  }
}
