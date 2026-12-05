import 'dart:math' as math;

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
/// Dialogue is drawn with [Text] widgets (not [TextPainter] inside paint) so
/// Google Fonts can repaint when Noto Sans KR finishes loading.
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

    return ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) {
        final style =
            AppTextStyles.speech.copyWith(color: AppColors.inkPixel);
        final textMax = (maxWidth - 20 * scale).clamp(8.0, maxWidth);

        var longest = 0.0;
        for (final line in lines) {
          final tp = TextPainter(
            text: TextSpan(text: line, style: style),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: textMax);
          longest = math.max(longest, tp.width);
        }

        final width = (longest + 20 * scale).clamp(24.0 * scale, maxWidth);
        final designH = AppSpacing.speechBubbleDesignHeight +
            (lines.length - 1) * AppSpacing.speechBubbleExtraLineDesignHeight;
        final height = designH * scale;

        return IgnorePointer(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(width, height),
                  painter: _SpeechBubbleFramePainter(
                    lineCount: lines.length,
                    outline: AppColors.inkPixel,
                    fill: AppColors.white,
                    scale: scale,
                  ),
                ),
                for (var i = 0; i < lines.length; i++)
                  Positioned(
                    left: 10 * scale,
                    top: (4 +
                            i *
                                AppSpacing
                                    .speechBubbleExtraLineDesignHeight) *
                        scale,
                    width: (width - 20 * scale).clamp(0.0, width),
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
        );
      },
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
