import 'package:flutter/material.dart';

import '../../models/hero_weapon_kind.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import 'hero_attack_controller.dart';
import 'sprite_sheet_frame.dart';

/// Basic attack VFX and the bow arrow, placed on the hero's 64 canvas.
///
/// Positions may leave the canvas; the parent stack must not clip.
class AttackVfx extends StatelessWidget {
  const AttackVfx({super.key, required this.controller, required this.scale});

  final HeroAttackController controller;

  /// Integer multiplier from source pixels to logical pixels.
  final int scale;

  /// Center of the VFX for [weapon], in source pixels on the 64 canvas.
  static Offset centerFor(HeroWeaponKind weapon) {
    switch (weapon) {
      case HeroWeaponKind.sword:
        return AppSpacing.swordVfxCenter;
      case HeroWeaponKind.staff:
        return AppSpacing.staffVfxCenter;
      case HeroWeaponKind.bow:
        return AppSpacing.bowArrowLaunchAnchor +
            const Offset(AppSpacing.bowArrowFlightDistance * 1.0, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    if (controller.arrowVisible) {
      final anchor = AppSpacing.bowArrowLaunchAnchor;
      final left =
          anchor.dx -
          AppSpacing.bowArrowWidth / AppSpacing.spriteCenterDivisor +
          controller.arrowOffset;
      final top =
          anchor.dy -
          AppSpacing.bowArrowHeight / AppSpacing.spriteCenterDivisor;
      children.add(
        Positioned(
          key: const ValueKey('hero-arrow'),
          left: left * scale,
          top: top * scale,
          width: (AppSpacing.bowArrowWidth * scale).toDouble(),
          height: (AppSpacing.bowArrowHeight * scale).toDouble(),
          child: Image.asset(
            ArtAssets.arrowProjectile,
            filterQuality: FilterQuality.none,
            fit: BoxFit.fill,
            gaplessPlayback: true,
          ),
        ),
      );
    }

    final frame = controller.vfxFrame;
    if (frame != null) {
      final center = centerFor(controller.weapon);
      final size = AppSpacing.vfxFrameSize;
      final half = size / AppSpacing.spriteCenterDivisor;
      children.add(
        Positioned(
          key: ValueKey(
            'attack-vfx:${HeroAttackController.vfxSheet(controller.weapon)}:$frame',
          ),
          left: (center.dx - half) * scale,
          top: (center.dy - half) * scale,
          width: (size * scale).toDouble(),
          height: (size * scale).toDouble(),
          child: SpriteSheetFrame(
            assetPath: HeroAttackController.vfxSheet(controller.weapon),
            frame: frame,
            frameCount: AppSpacing.vfxSheetCellCount,
            frameWidth: size,
            frameHeight: size,
            scale: scale,
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }
}
