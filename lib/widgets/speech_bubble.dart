import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Pixel speech bubble (box + left-bottom tail) for the home island scene.
///
/// Accepts one or more [lines]. Width grows with the longest line (capped by
/// [maxWidth]); height follows the laid-out text. Geometry follows the Figma
/// local-coordinate recipe.
///
/// The painted box hugs the text + padding via [IntrinsicWidth] so the frame
/// and dialogue share one width.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.lines,
    required this.maxWidth,
    this.scale = 1,
  });

  final List<String> lines;
  final double maxWidth;

  /// Scales design-pixel geometry (typically partyHeight / party design height).
  final double scale;

  @override
  Widget build(BuildContext context) {
    assert(lines.isNotEmpty, 'SpeechBubble requires at least one line');

    final style = AppTextStyles.speech.copyWith(color: AppColors.inkPixel);
    final tailHeight = AppSpacing.speechBubbleTailDesignHeight * scale;

    return IgnorePointer(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: 24 * scale, maxWidth: maxWidth),
        child: IntrinsicWidth(
          child: CustomPaint(
            painter: _SpeechBubbleFramePainter(
              outline: AppColors.inkPixel,
              fill: AppColors.white,
              scale: scale,
              tailHeight: tailHeight,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.speechBubblePadHDesign * scale,
                right: AppSpacing.speechBubblePadHDesign * scale,
                top: AppSpacing.speechBubblePadTopDesign * scale,
                bottom:
                    AppSpacing.speechBubblePadBottomDesign * scale + tailHeight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in lines)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws only the pixel box + tail; dialogue is layered as [Text] above.
class _SpeechBubbleFramePainter extends CustomPainter {
  _SpeechBubbleFramePainter({
    required this.outline,
    required this.fill,
    required this.scale,
    required this.tailHeight,
  });

  final Color outline;
  final Color fill;
  final double scale;
  final double tailHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final sy = scale;
    final boxH = (size.height - tailHeight).clamp(0.0, size.height);

    double dy(double y) => y * sy;
    double dh(double h) => h * sy;

    final outlinePaint = Paint()..color = outline;
    final fillPaint = Paint()..color = fill;

    // Outer horizontal band.
    canvas.drawRect(Rect.fromLTWH(0, dy(2), w, boxH - dh(4)), outlinePaint);
    // Outer vertical band → 2px pixel corners.
    canvas.drawRect(Rect.fromLTWH(2, 0, w - 4, boxH), outlinePaint);
    // Inner fill.
    canvas.drawRect(Rect.fromLTWH(2, dy(2), w - 4, boxH - dh(4)), fillPaint);

    // Tail (left-bottom; same local X as the long-bubble recipe).
    final tailTop = boxH - dh(2);
    final tx = sy;
    canvas.drawRect(Rect.fromLTWH(8 * tx, tailTop, 8 * tx, dh(2)), fillPaint);
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, tailTop + dh(2), 8 * tx, dh(2)),
      outlinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, tailTop + dh(2), 6 * tx, dh(2)),
      fillPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, tailTop + dh(4), 4 * tx, dh(2)),
      outlinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(6 * tx, tailTop, 2 * tx, dh(4)),
      outlinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeechBubbleFramePainter oldDelegate) {
    return oldDelegate.outline != outline ||
        oldDelegate.fill != fill ||
        oldDelegate.scale != scale ||
        oldDelegate.tailHeight != tailHeight;
  }
}
