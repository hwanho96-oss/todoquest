import 'package:flutter/material.dart';

/// Shared color constants that are not background-palette specific.
abstract final class AppColors {
  static const Color transparent = Colors.transparent;
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Default sky / teal screen background (#2F86A6).
  static const Color skyTeal = Color(0xFF2F86A6);

  /// White at ~12% opacity for translucent input fields on dark backgrounds.
  static const Color white12 = Color(0x1FFFFFFF);

  /// Soft white border for translucent fields.
  static const Color white24 = Color(0x3DFFFFFF);

  /// Slightly dimmed white for secondary / hint text.
  static const Color white70 = Color(0xB3FFFFFF);

  /// Dark text for light backgrounds.
  static const Color ink = Color(0xFF1A1A1A);

  /// Secondary dark text for light backgrounds.
  static const Color inkSecondary = Color(0xFF5C5C5C);

  /// Light field fill for bright backgrounds (~12% black).
  static const Color black12 = Color(0x1F000000);

  /// Soft dark border for light fields.
  static const Color black24 = Color(0x3D000000);

  /// Fill for missing art placeholders.
  static const Color placeholderFill = Color(0xFFBDBDBD);

  /// Border for missing art placeholders.
  static const Color placeholderBorder = Color(0xFF757575);
}
