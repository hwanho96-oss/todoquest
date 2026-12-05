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
    final textMax = (maxWidth - 20 * scale).clamp(8.0, maxWidth);

    var longest = 0.0;
    final painters = <TextPainter>[];
    for (final line in lines) {
      final tp = TextPainter(
        text: TextSpan(text: line, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: textMax);
      painters.add(tp);
      longest = math.max(longest, tp.width);
    }

    final width = (longest + 20 * scale).clamp(24.0 * scale, maxWidth);
    final designH = AppSpacing.speechBubbleDesignHeight +
        (lines.length - 1) * AppSpacing.speechBubbleExtraLineDesignHeight;
    final height = designH * scale;

    return IgnorePointer(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SpeechBubblePainter(
          painters: painters,
          textStyle: style,
          outline: AppColors.inkPixel,
          fill: AppColors.white,
          scale: scale,
        ),
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  _SpeechBubblePainter({
    required this.painters,
    required this.textStyle,
    required this.outline,
    required this.fill,
    required this.scale,
  });

  final List<TextPainter> painters;
  final TextStyle textStyle;
  final Color outline;
  final Color fill;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final sy = scale;
    final lineCount = painters.length;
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

    for (var i = 0; i < painters.length; i++) {
      final textY =
          dy(4 + i * AppSpacing.speechBubbleExtraLineDesignHeight);
      painters[i].paint(canvas, Offset(10 * tx, textY));
    }
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) {
    return oldDelegate.painters != painters ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.outline != outline ||
        oldDelegate.fill != fill ||
        oldDelegate.scale != scale;
  }
}
