import 'package:flutter/material.dart';

import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/art_assets.dart';

/// Art and placement of the monster for one beach wave.
class BeachMonsterSpec {
  const BeachMonsterSpec({
    required this.sheet,
    required this.shadow,
    required this.wave,
  });

  final String sheet;
  final String shadow;
  final int wave;

  static BeachMonsterSpec forWave(int wave) {
    switch (wave) {
      case 1:
        return const BeachMonsterSpec(
          sheet: ArtAssets.beachMonkeySidekickIdle,
          shadow: ArtAssets.monsterShadow32,
          wave: 1,
        );
      case 2:
        return const BeachMonsterSpec(
          sheet: ArtAssets.beachMonkeyBossIdle,
          shadow: ArtAssets.monsterShadow88,
          wave: 2,
        );
      default:
        return const BeachMonsterSpec(
          sheet: ArtAssets.beachSkeletonIdle,
          shadow: ArtAssets.monsterShadow16,
          wave: 0,
        );
    }
  }

  bool get isBoss => wave == AppSpacing.beachMonsterFeet.length - 1;

  Offset get foot => AppSpacing.beachMonsterFeet[wave];
  int get footRow => AppSpacing.beachMonsterFootRows[wave];
  int get centerX => AppSpacing.beachMonsterCenters[wave];
  int get frameWidth => AppSpacing.beachMonsterFrameWidths[wave];
  int get frameHeight => AppSpacing.beachMonsterFrameHeights[wave];
  int get frameCount => AppSpacing.beachMonsterFrameCounts[wave];
  int get topRow => AppSpacing.beachMonsterTopRows[wave];
  int get shadowWidth => AppSpacing.beachMonsterShadowWidths[wave];
  int get shadowHeight => AppSpacing.beachMonsterShadowHeights[wave];

  Duration get frameDuration {
    switch (wave) {
      case 1:
        return AppDurations.beachSidekickIdleFrame;
      case 2:
        return AppDurations.beachBossIdleFrame;
      default:
        return AppDurations.beachSkeletonIdleFrame;
    }
  }

  /// Top-left of the monster frame on the island, in source pixels.
  Offset get origin => Offset(foot.dx - centerX, foot.dy - footRow);
}
