import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Frosted glass panel: translucent fill + backdrop blur.
///
/// Intended for:
/// - task cards ([AppColors.cardTeal] at 20% / 70%)
/// - floating tab bar (white 20%)
/// - fullscreen sheet when a glass look is needed
///
/// Callers pass theme tokens for [color] / [border]. No hex or asset paths here.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    required this.color,
    this.borderRadius,
    this.border,
    this.blurSigma = 12,
    this.padding,
  });

  final Widget child;

  /// Fill color from [AppColors] or a [BackgroundPalette] token.
  final Color color;

  /// Defaults to [AppSpacing.radiusCard] when null.
  final BorderRadius? borderRadius;

  final Border? border;

  /// Backdrop blur strength. Figma Glass is approximate; tune by eye.
  final double blurSigma;

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final radius =
        borderRadius ?? BorderRadius.circular(AppSpacing.radiusCard);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: radius,
            border: border,
          ),
          child: padding == null
              ? child
              : Padding(padding: padding!, child: child),
        ),
      ),
    );
  }
}
