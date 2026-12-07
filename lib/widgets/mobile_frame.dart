import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Phone-sized content area on wide screens (e.g. web desktop).
///
/// On narrow widths the child fills the viewport. [MediaQuery] size is
/// overridden to match the inner frame so layouts behave like a phone.
///
/// Width is floored and the left edge is rounded to whole device pixels so
/// scrims and the page background share one edge (no bright seam).
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > AppSpacing.mobileFrameBreakpoint;
        if (!wide) {
          return child;
        }

        final dpr = MediaQuery.devicePixelRatioOf(context);
        final maxWidth = constraints.maxWidth
            .clamp(0.0, AppSpacing.mobileFrameMaxWidth)
            .toDouble();
        final frameWidth = (maxWidth * dpr).floor() / dpr;
        final frameHeight = constraints.maxHeight;
        final rawLeft = (constraints.maxWidth - frameWidth) / 2;
        final left = (rawLeft * dpr).round() / dpr;

        return ColoredBox(
          color: AppColors.ink,
          child: SizedBox(
            width: constraints.maxWidth,
            height: frameHeight,
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  top: 0,
                  width: frameWidth,
                  height: frameHeight,
                  child: MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(size: Size(frameWidth, frameHeight)),
                    child: ClipRect(child: child),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
