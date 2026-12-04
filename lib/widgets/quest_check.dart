import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Cyan-style quest check for home task rows.
///
/// Incomplete uses [ArtAssets.iconCheckUnchecked] (gray tile), not the official
/// Off asset [ArtAssets.iconCheckOff] (white tile). Completed uses
/// [ArtAssets.iconCheckOn].
class QuestCheck extends StatelessWidget {
  const QuestCheck({
    super.key,
    required this.isCompleted,
    this.size,
  });

  final bool isCompleted;

  /// Absolute pixel size. When null, uses [AppSpacing.checkSizeFactor] of the
  /// current screen width (design 20 / 402).
  final double? size;

  @override
  Widget build(BuildContext context) {
    final resolvedSize =
        size ?? MediaQuery.sizeOf(context).width * AppSpacing.checkSizeFactor;

    return SafeAssetImage(
      assetPath:
          isCompleted ? ArtAssets.iconCheckOn : ArtAssets.iconCheckUnchecked,
      label: isCompleted ? 'check_on' : 'check_unchecked',
      width: resolvedSize,
      height: resolvedSize,
    );
  }
}
