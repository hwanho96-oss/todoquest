import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Pixel-framed "memory shard" toast on the home scene (visual only).
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;

  /// Reserved for a future codex route; defaults to no-op.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$title. $subtitle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            return SizedBox(
              width: w,
              height: h,
              child: CustomPaint(
                painter: const _MemoryFramePainter(
                  outline: AppColors.inkPixel,
                  fill: AppColors.memoryFill,
                  highlight: AppColors.white,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: w * AppSpacing.memoryIconLeftFactor,
                      top: h * AppSpacing.memoryIconTopFactor,
                      width: w * AppSpacing.memoryIconWidthFactor,
                      height: h * AppSpacing.memoryIconHeightFactor,
                      child: SafeAssetImage(
                        assetPath: ArtAssets.iconSparkleGold,
                        label: 'sparkle',
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      left: w * AppSpacing.memoryTitleLeftFactor,
                      right: AppSpacing.sm,
                      top: h * AppSpacing.memoryTitleTopFactor,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.memoryTitle.copyWith(
                          color: AppColors.inkPixel,
                        ),
                      ),
                    ),
                    Positioned(
                      left: w * AppSpacing.memoryTitleLeftFactor,
                      right: AppSpacing.sm,
                      top: h * AppSpacing.memorySubTopFactor,
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.memorySub.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MemoryFramePainter extends CustomPainter {
  const _MemoryFramePainter({
    required this.outline,
    required this.fill,
    required this.highlight,
  });

  final Color outline;
  final Color fill;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Spec local coords assume 268×64; scale uniformly.
    final sx = w / 268;
    final sy = h / 64;

    final outlinePaint = Paint()..color = outline;
    final fillPaint = Paint()..color = fill;
    final highlightPaint = Paint()..color = highlight;

    // Outer horizontal: (0, 2) 268×60
    canvas.drawRect(
      Rect.fromLTWH(0, 2 * sy, 268 * sx, 60 * sy),
      outlinePaint,
    );
    // Outer vertical: (2, 0) 264×64
    canvas.drawRect(
      Rect.fromLTWH(2 * sx, 0, 264 * sx, 64 * sy),
      outlinePaint,
    );
    // Inner fill: (2, 2) 264×60
    canvas.drawRect(
      Rect.fromLTWH(2 * sx, 2 * sy, 264 * sx, 60 * sy),
      fillPaint,
    );
    // Top inner highlight: (2, 2) 264×2
    canvas.drawRect(
      Rect.fromLTWH(2 * sx, 2 * sy, 264 * sx, 2 * sy),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MemoryFramePainter oldDelegate) {
    return oldDelegate.outline != outline ||
        oldDelegate.fill != fill ||
        oldDelegate.highlight != highlight;
  }
}
