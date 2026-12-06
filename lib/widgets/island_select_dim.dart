import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_durations.dart';

/// Semi-transparent scrim shown while island selection mode is active.
class IslandSelectDim extends StatelessWidget {
  const IslandSelectDim({
    super.key,
    required this.visible,
    this.absorbPointers = false,
    this.onEnd,
  });

  final bool visible;

  /// When true, blocks hits while [visible].
  final bool absorbPointers;

  /// Called when a fade in / out finishes.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !absorbPointers || !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppDurations.islandSelectDimDuration,
        onEnd: onEnd,
        child: const ColoredBox(color: AppColors.islandSelectDim),
      ),
    );
  }
}
