import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Thin drag/tap handle for expanding or collapsing the home task band.
///
/// Hit target is the bar plus [AppSpacing.handleHitPadding] vertical padding
/// so list scroll and PageView swipes are not stolen by a tall drag zone.
class PanelHandle extends StatelessWidget {
  const PanelHandle({
    super.key,
    required this.widthFactor,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  /// Width as a fraction of parent width (collapsed 134/402, expanded 177/402).
  final double widthFactor;

  final VoidCallback onTap;
  final GestureDragStartCallback onDragStart;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onVerticalDragStart: onDragStart,
      onVerticalDragUpdate: onDragUpdate,
      onVerticalDragEnd: onDragEnd,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.handleHitPadding,
        ),
        child: Center(
          child: FractionallySizedBox(
            widthFactor: widthFactor,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.handle,
                borderRadius: BorderRadius.circular(AppSpacing.radiusHandle),
              ),
              child: const SizedBox(height: AppSpacing.handleHeight),
            ),
          ),
        ),
      ),
    );
  }
}
