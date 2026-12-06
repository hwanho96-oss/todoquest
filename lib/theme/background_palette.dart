import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'art_assets.dart';

/// Visual tokens for a background choice.
///
/// Widgets must read colors from a [BackgroundPalette] (or [AppColors]),
/// never hard-code hex values inline.
class BackgroundPalette {
  const BackgroundPalette({
    required this.id,
    this.imageAsset,
    required this.screenBg,
    required this.fieldBg,
    required this.fieldBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.buttonBg,
    required this.buttonText,
    required this.isLight,
    required this.groupBg,
    required this.inputBg,
    required this.accent,
    required this.accentText,
    required this.buttonDisabledBg,
    required this.buttonDisabledText,
  });

  final String id;

  /// Optional full-bleed background image under [screenBg].
  final String? imageAsset;

  final Color screenBg;
  final Color fieldBg;
  final Color fieldBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color buttonBg;
  final Color buttonText;
  final bool isLight;

  /// Create-form section card fill.
  final Color groupBg;

  /// Create-form input, switch track and round button fill.
  final Color inputBg;

  /// Highlight fill: selected segment, enabled primary button.
  final Color accent;

  /// Text on [accent].
  final Color accentText;

  /// Disabled primary button fill.
  final Color buttonDisabledBg;

  /// Disabled primary button text.
  final Color buttonDisabledText;

  /// Relative luminance of [color] (0 = black, 1 = white).
  static double luminanceOf(Color color) => color.computeLuminance();

  /// Whether [color] is bright enough to need dark foreground text.
  static bool isLightColor(Color color) => luminanceOf(color) > 0.45;

  /// Picks primary text that contrasts with [background].
  static Color contrastingText(Color background) =>
      isLightColor(background) ? AppColors.ink : AppColors.white;

  /// Picks secondary / hint text that contrasts with [background].
  static Color contrastingSecondaryText(Color background) =>
      isLightColor(background) ? AppColors.inkSecondary : AppColors.white70;

  /// Builds a safe palette when no registered entry exists for [id].
  ///
  /// Uses [fallbackBg] (or [AppColors.skyFallback]) and derives text / field
  /// colors from background brightness.
  static BackgroundPalette fallback({
    required String id,
    Color? fallbackBg,
    String? imageAsset,
  }) {
    final bg = fallbackBg ?? AppColors.skyFallback;
    final light = isLightColor(bg);

    return BackgroundPalette(
      id: id,
      imageAsset: imageAsset,
      screenBg: bg,
      fieldBg: light ? AppColors.black12 : AppColors.white12,
      fieldBorder: light ? AppColors.black24 : AppColors.white24,
      textPrimary: contrastingText(bg),
      textSecondary: contrastingSecondaryText(bg),
      buttonBg: light ? AppColors.ink : AppColors.white,
      buttonText: light ? AppColors.white : AppColors.ink,
      isLight: light,
      groupBg: light ? AppColors.black12 : AppColors.cardTeal20,
      inputBg: light ? AppColors.black12 : AppColors.fieldInset,
      accent: AppColors.rewardGold,
      accentText: AppColors.textOnGold,
      buttonDisabledBg: light ? AppColors.black12 : AppColors.cardTeal70,
      buttonDisabledText: light ? AppColors.inkSecondary : AppColors.white40,
    );
  }
}

/// Registry of known background palettes.
abstract final class BackgroundPalettes {
  static const String defaultId = 'sky';

  static const BackgroundPalette sky = BackgroundPalette(
    id: defaultId,
    imageAsset: ArtAssets.skyBackgroundPath,
    screenBg: AppColors.skyFallback,
    fieldBg: AppColors.white12,
    fieldBorder: AppColors.white24,
    textPrimary: AppColors.white,
    textSecondary: AppColors.white70,
    buttonBg: AppColors.white,
    buttonText: AppColors.ink,
    isLight: false,
    groupBg: AppColors.cardTeal20,
    inputBg: AppColors.fieldInset,
    accent: AppColors.rewardGold,
    accentText: AppColors.textOnGold,
    buttonDisabledBg: AppColors.cardTeal70,
    buttonDisabledText: AppColors.white40,
  );

  static const Map<String, BackgroundPalette> all = {
    defaultId: sky,
  };

  /// Returns the palette for [id], or a brightness-based fallback.
  static BackgroundPalette resolve(String? id, {Color? fallbackBg}) {
    final key = id ?? defaultId;
    final known = all[key];
    if (known != null) return known;
    return BackgroundPalette.fallback(
      id: key,
      fallbackBg: fallbackBg,
    );
  }
}
