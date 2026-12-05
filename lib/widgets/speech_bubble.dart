import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Pixel speech bubble (box + left-bottom tail) for the home island scene.
///
/// Accepts one or more [lines]. Width grows with the longest line (capped by
/// [maxWidth]); height grows with line count. Geometry follows the Figma
/// local-coordinate recipe.
///
/// Width comes from [IntrinsicWidth] so Google Fonts can relayout when Noto
/// Sans KR finishes loading (no pre-measured [TextPainter] width).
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

    final style =
        AppTextStyles.speech.copyWith(color: AppColors.inkPixel);
    final designH = AppSpacing.speechBubbleDesignHeight +
        (lines.length - 1) * AppSpacing.speechBubbleExtraLineDesignHeight;
    final height = designH * scale;

    return IgnorePointer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 24 * scale,
          maxWidth: maxWidth,
        ),
        child: CustomPaint(
          painter: _SpeechBubbleFramePainter(
            lineCount: lines.length,
            outline: AppColors.inkPixel,
            fill: AppColors.white,
            scale: scale,
          ),
          child: SizedBox(
            height: height,
            child: Padding(
              padding: EdgeInsets.only(
                left: 10 * scale,
                right: 10 * scale,
                top: 4 * scale,
              ),
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < lines.length; i++)
                      SizedBox(
                        height: i < lines.length - 1
                            ? AppSpacing.speechBubbleExtraLineDesignHeight *
                                scale
                            : null,
                        child: Text(
                          lines[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                  ],
                ),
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
    required this.lineCount,
    required this.outline,
    required this.fill,
    required this.scale,
  });

  final int lineCount;
  final Color outline;
  final Color fill;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final sy = scale;
    final boxDesignH = 26.0 +
        (lineCount - 1) * AppSpacing.speechBubbleExtraLineDesignHeight;

    double dy(double y) => y * sy;
    double dh(double h) => h * sy;

    final outlinePaint = Paint()..color = outline;
    final fillPaint = Paint()..color = fill;

    // Outer horizontal band.
    canvas.drawRect(
      Rect.fromLTWH(0, dy(2), w, dh(boxDesignH - 4)),
      outlinePaint,
    );
    // Outer vertical band → 2px pixel corners.
    canvas.drawRect(
      Rect.fromLTWH(2, 0, w - 4, dh(boxDesignH)),
      outlinePaint,
    );
    // Inner fill.
    canvas.drawRect(
      Rect.fromLTWH(2, dy(2), w - 4, dh(boxDesignH - 4)),
      fillPaint,
    );

    // Tail (left-bottom; same local X as the long-bubble recipe).
    final tailTop = boxDesignH - 2;
    final tx = sy;
    canvas.drawRect(Rect.fromLTWH(8 * tx, dy(tailTop), 8 * tx, dh(2)), fillPaint);
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, dy(tailTop + 2), 8 * tx, dh(2)),
      outlinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, dy(tailTop + 2), 6 * tx, dh(2)),
      fillPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(8 * tx, dy(tailTop + 4), 4 * tx, dh(2)),
      outlinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(6 * tx, dy(tailTop), 2 * tx, dh(4)),
      outlinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeechBubbleFramePainter oldDelegate) {
    return oldDelegate.lineCount != lineCount ||
        oldDelegate.outline != outline ||
        oldDelegate.fill != fill ||
        oldDelegate.scale != scale;
  }
}
