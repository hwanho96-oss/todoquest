import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Loads an asset image; if missing, shows a gray box labeled with [label].
///
/// Keeps the app running when art files are not yet checked in.
class SafeAssetImage extends StatelessWidget {
  const SafeAssetImage({
    super.key,
    required this.assetPath,
    required this.label,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.none,
  });

  final String assetPath;
  final String label;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: filterQuality,
      errorBuilder: (context, error, stackTrace) {
        return _MissingArtPlaceholder(
          label: label,
          width: width,
          height: height,
        );
      },
    );
  }
}

class _MissingArtPlaceholder extends StatelessWidget {
  const _MissingArtPlaceholder({
    required this.label,
    this.width,
    this.height,
  });

  final String label;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.placeholderFill,
          border: Border.all(color: AppColors.placeholderBorder),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
