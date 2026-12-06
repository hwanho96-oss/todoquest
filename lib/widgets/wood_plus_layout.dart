import 'dart:math' as math;
import 'dart:ui';

import '../theme/app_spacing.dart';

/// Wood-plus button rect in full-screen coordinates (origin top-left).
///
/// Home body spans from below the status bar ([topInset]) to the floating
/// tab bar ([tabOccupied]); every tab uses this so the button never jumps.
Rect woodPlusRect({
  required Size screen,
  required double topInset,
  required double tabOccupied,
}) {
  final bodyHeight = math.max(0.0, screen.height - topInset - tabOccupied);
  final width = screen.width * AppSpacing.plusWidthFactor;
  final height = bodyHeight * AppSpacing.plusHeightInHomeFactor;
  final bottom = tabOccupied + bodyHeight * AppSpacing.plusBottomFromTabFactor;
  return Rect.fromLTWH(
    screen.width * AppSpacing.plusLeftFactor,
    screen.height - bottom - height,
    width,
    height,
  );
}

/// Height the wood-plus covers above the tab-bar top (scroll end clearance).
double woodPlusClearance({
  required Size screen,
  required double topInset,
  required double tabOccupied,
}) {
  final rect = woodPlusRect(
    screen: screen,
    topInset: topInset,
    tabOccupied: tabOccupied,
  );
  return math.max(0.0, screen.height - tabOccupied - rect.top);
}
