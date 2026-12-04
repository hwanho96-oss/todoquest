/// Spacing and sizing tokens used across the app shell.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;

  static const double navIconSize = 24;
  static const double navIconSizeSelected = 28;
  static const double headerIconSize = 20;
  static const double headerLogoHeight = 28;
  static const double checkIconSize = 22;
  static const double fabSize = 56;
  static const double pageDotSize = 6;
  static const double handleWidthFactor = 0.22;
  static const double handleHeight = 5;

  /// Above this width, wrap the app in a centered phone frame.
  static const double mobileFrameBreakpoint = 600;

  /// Max content width inside [MobileFrame] on wide screens.
  static const double mobileFrameMaxWidth = 430;

  /// Collapsed home task panel height as a fraction of screen height.
  static const double taskAreaCollapsedHeightFactor = 0.34;

  /// Island width as a fraction of available scene width.
  static const double islandWidthFactor = 0.88;

  /// Character width as a fraction of island width.
  static const double characterWidthFactor = 0.42;
}
