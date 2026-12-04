import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Pixel speech bubble (box + left-bottom tail) for the home island scene.
///
/// Geometry follows the Figma local-coordinate recipe; only the horizontal
/// span shrinks for short phrases, while Y / tail stay the same.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.text,
    required this.width,
    required this.height,
  });

  final String text;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _SpeechBubblePainter(
        text: text,
        textStyle: AppTextStyles.speech.copyWith(color: AppColors.inkPixel),
        outline: AppColors.inkPixel,
        fill: AppColors.white,
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  _SpeechBubblePainter({
    required this.text,
    required this.textStyle,
    required this.outline,
    required this.fill,
  });

  final String text;
  final TextStyle textStyle;
  final Color outline;
  final Color fill;

  /// Design height covering the 26px box plus the 4px tail tip.
  static const double _designHeight = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final sy = size.height / _designHeight;

    double dy(double y) => y * sy;
    double dh(double h) => h * sy;

    final outlinePaint = Paint()..color = outline;
    final fillPaint = Paint()..color = fill;

    // Outer horizontal: (0, 2) w×22
    canvas.drawRect(
      Rect.fromLTWH(0, dy(2), w, dh(22)),
      outlinePaint,
    );
    // Outer vertical: (2, 0) (w-4)×26 → 2px pixel corners
    canvas.drawRect(
      Rect.fromLTWH(2, 0, w - 4, dh(26)),
      outlinePaint,
    );
    // Inner fill: (2, 2) (w-4)×22
    canvas.drawRect(
      Rect.fromLTWH(2, dy(2), w - 4, dh(22)),
      fillPaint,
    );

    // Tail (left-bottom; same local X as the long-bubble recipe).
    canvas.drawRect(Rect.fromLTWH(8, dy(24), 8, dh(2)), fillPaint);
    canvas.drawRect(Rect.fromLTWH(8, dy(26), 8, dh(2)), outlinePaint);
    canvas.drawRect(Rect.fromLTWH(8, dy(26), 6, dh(2)), fillPaint);
    canvas.drawRect(Rect.fromLTWH(8, dy(28), 4, dh(2)), outlinePaint);
    canvas.drawRect(Rect.fromLTWH(6, dy(24), 2, dh(4)), outlinePaint);

    final tp = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: (w - 20).clamp(8.0, w));

    tp.paint(canvas, Offset(10, dy(4)));
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.textStyle != textStyle ||
        oldDelegate.outline != outline ||
        oldDelegate.fill != fill;
  }
}
