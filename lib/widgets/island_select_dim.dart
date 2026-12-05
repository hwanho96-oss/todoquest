import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_durations.dart';

/// Semi-transparent scrim shown while island selection mode is active.
class IslandSelectDim extends StatelessWidget {
  const IslandSelectDim({
    super.key,
    required this.visible,
    this.absorbPointers = false,
  });

  final bool visible;

  /// When true, blocks hits while [visible] (e.g. over the tab bar).
  final bool absorbPointers;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !absorbPointers || !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppDurations.islandSelectDimDuration,
        child: const ColoredBox(color: AppColors.islandSelectDim),
      ),
    );
  }
}
