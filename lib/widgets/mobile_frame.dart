import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Centers a phone-sized content area on wide screens (e.g. web desktop).
///
/// On narrow widths the child fills the viewport. [MediaQuery] size is
/// overridden to match the inner frame so layouts behave like a phone.
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth > AppSpacing.mobileFrameBreakpoint;
        if (!wide) {
          return child;
        }

        final frameWidth = constraints.maxWidth
            .clamp(0.0, AppSpacing.mobileFrameMaxWidth)
            .toDouble();
        final frameHeight = constraints.maxHeight;

        return ColoredBox(
          color: AppColors.ink,
          child: Center(
            child: SizedBox(
              width: frameWidth,
              height: frameHeight,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: Size(frameWidth, frameHeight),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
