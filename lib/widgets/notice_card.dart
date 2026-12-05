import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Pixel-framed notice box (memory toast, all-tasks-done, etc.).
///
/// Width and height follow parent constraints — no fixed logical widths.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Optional leading icon (e.g. memory sparkle). When null, [title] is
  /// centered inside the frame.
  final Widget? icon;

  /// Reserved for a future route; defaults to no-op.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasIcon = icon != null;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final semanticsLabel =
        hasSubtitle ? '$title. $subtitle' : title;

    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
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
                painter: const NoticeFramePainter(
                  outline: AppColors.inkPixel,
                  fill: AppColors.memoryFill,
                  highlight: AppColors.white,
                ),
                child: hasIcon
                    ? _MemoryStyleContent(
                        width: w,
                        height: h,
                        title: title,
                        subtitle: subtitle,
                        icon: icon!,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Center(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.memoryTitle.copyWith(
                              color: AppColors.inkPixel,
                            ),
                          ),
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Memory-card layout: icon left, title + subtitle stacked to the right.
class _MemoryStyleContent extends StatelessWidget {
  const _MemoryStyleContent({
    required this.width,
    required this.height,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final double width;
  final double height;
  final String title;
  final String? subtitle;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final h = height;

    return Stack(
      children: [
        Positioned(
          left: w * AppSpacing.memoryIconLeftFactor,
          top: h * AppSpacing.memoryIconTopFactor,
          width: w * AppSpacing.memoryIconWidthFactor,
          height: h * AppSpacing.memoryIconHeightFactor,
          child: icon,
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
        if (subtitle != null && subtitle!.isNotEmpty)
          Positioned(
            left: w * AppSpacing.memoryTitleLeftFactor,
            right: AppSpacing.sm,
            top: h * AppSpacing.memorySubTopFactor,
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.memorySub.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Pixel frame: ink outline, memory fill, top white highlight.
class NoticeFramePainter extends CustomPainter {
  const NoticeFramePainter({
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
  bool shouldRepaint(covariant NoticeFramePainter oldDelegate) {
    return oldDelegate.outline != outline ||
        oldDelegate.fill != fill ||
        oldDelegate.highlight != highlight;
  }
}
