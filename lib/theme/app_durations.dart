import 'package:flutter/animation.dart';

/// Duration and curve tokens used across motion in the app.
abstract final class AppDurations {
  /// How long the pull spinner keeps spinning before the sheet expands.
  static const Duration pullToExpandSpinDuration = Duration(milliseconds: 400);

  /// Home task sheet expand animation.
  static const Duration homeSheetExpandDuration = Duration(milliseconds: 520);

  /// Home task sheet collapse animation.
  static const Duration homeSheetCollapseDuration = Duration(milliseconds: 420);

  /// Curve applied while the home task sheet expands.
  static const Curve homeSheetExpandCurve = Curves.easeOutCubic;

  /// Curve applied while the home task sheet collapses.
  static const Curve homeSheetCollapseCurve = Curves.easeInOutCubic;

  /// Crossfade when swapping collapsed ↔ expanded sheet body / chrome.
  static const Duration homeSheetBodyFadeDuration = Duration(milliseconds: 220);

  /// How long the page label stays visible after the last horizontal swipe.
  static const Duration pageLabelHideDelay = Duration(seconds: 2);

  /// How long page dots stay visible after the last horizontal swipe.
  static const Duration pageDotsHideDelay = Duration(seconds: 5);

  /// Fade duration when the page label disappears.
  static const Duration pageLabelFadeDuration = Duration(milliseconds: 700);

  /// Fade duration when page dots disappear.
  static const Duration pageDotsFadeDuration = Duration(milliseconds: 1000);

  /// Fade duration when page dots / label appear.
  static const Duration pageDotsAppearDuration = Duration(milliseconds: 180);

  /// Curve for page-dot / label fade-out.
  static const Curve pageDotsFadeCurve = Curves.easeOut;
}
