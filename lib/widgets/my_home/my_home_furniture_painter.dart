import 'package:flutter/material.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Temporary shape for one furniture kind.
class MyHomeFurniturePainter extends CustomPainter {
  const MyHomeFurniturePainter({required this.id, required this.dragging});

  final String id;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = dragging
          ? AppColors.myHomeDragHighlight
          : AppColors.myHomeOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = dragging
          ? AppSpacing.myHomeDragBorderWidth
          : AppSpacing.myHomeOutlineWidth;

    switch (id) {
      case MyHomeFurniture.sofaId:
        _sofa(canvas, size, stroke);
      case MyHomeFurniture.tvId:
        _tv(canvas, size, stroke);
      case MyHomeFurniture.plantId:
        _plant(canvas, size, stroke);
      default:
        _chair(canvas, size, stroke);
    }
  }

  void _box(Canvas canvas, Rect rect, Color fill, Paint stroke) {
    final shape = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(AppSpacing.radiusSm),
    );
    canvas.drawRRect(shape, Paint()..color = fill);
    canvas.drawRRect(shape, stroke);
  }

  void _chair(Canvas canvas, Size size, Paint stroke) {
    final w = size.width;
    final h = size.height;
    _box(
      canvas,
      Rect.fromLTWH(w * 0.30, 0, w * 0.40, h * 0.62),
      AppColors.myHomeChair,
      stroke,
    );
    _box(
      canvas,
      Rect.fromLTWH(w * 0.20, h * 0.48, w * 0.60, h * 0.24),
      AppColors.myHomeChair,
      stroke,
    );
    final legs = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.strokeWidth;
    canvas.drawLine(Offset(w * 0.26, h * 0.72), Offset(w * 0.26, h), legs);
    canvas.drawLine(Offset(w * 0.74, h * 0.72), Offset(w * 0.74, h), legs);
  }

  void _sofa(Canvas canvas, Size size, Paint stroke) {
    final w = size.width;
    final h = size.height;
    _box(
      canvas,
      Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.84, h * 0.48),
      AppColors.myHomeSofa,
      stroke,
    );
    _box(
      canvas,
      Rect.fromLTWH(0, h * 0.42, w, h * 0.38),
      AppColors.myHomeSofa,
      stroke,
    );
    _box(
      canvas,
      Rect.fromLTWH(0, h * 0.32, w * 0.14, h * 0.50),
      AppColors.myHomeSofa,
      stroke,
    );
    _box(
      canvas,
      Rect.fromLTWH(w * 0.86, h * 0.32, w * 0.14, h * 0.50),
      AppColors.myHomeSofa,
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.5, h * 0.42),
      Offset(w * 0.5, h * 0.80),
      stroke,
    );
  }

  void _tv(Canvas canvas, Size size, Paint stroke) {
    final w = size.width;
    final h = size.height;
    _box(
      canvas,
      Rect.fromLTWH(w * 0.08, 0, w * 0.84, h * 0.66),
      AppColors.myHomeTvFrame,
      stroke,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.15, h * 0.08, w * 0.70, h * 0.50),
      Paint()..color = AppColors.myHomeTvScreen,
    );
    _box(
      canvas,
      Rect.fromLTWH(w * 0.44, h * 0.66, w * 0.12, h * 0.18),
      AppColors.myHomeTvFrame,
      stroke,
    );
    _box(
      canvas,
      Rect.fromLTWH(w * 0.28, h * 0.84, w * 0.44, h * 0.16),
      AppColors.myHomeTvFrame,
      stroke,
    );
  }

  void _plant(Canvas canvas, Size size, Paint stroke) {
    final w = size.width;
    final h = size.height;
    final leaf = Paint()..color = AppColors.myHomePlantLeaf;
    final leaves = [
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.24),
        width: w * 0.34,
        height: h * 0.46,
      ),
      Rect.fromCenter(
        center: Offset(w * 0.32, h * 0.36),
        width: w * 0.32,
        height: h * 0.32,
      ),
      Rect.fromCenter(
        center: Offset(w * 0.68, h * 0.36),
        width: w * 0.32,
        height: h * 0.32,
      ),
    ];
    for (final rect in leaves) {
      canvas.drawOval(rect, leaf);
      canvas.drawOval(rect, stroke);
    }
    final pot = Path()
      ..moveTo(w * 0.30, h * 0.58)
      ..lineTo(w * 0.70, h * 0.58)
      ..lineTo(w * 0.62, h)
      ..lineTo(w * 0.38, h)
      ..close();
    canvas.drawPath(pot, Paint()..color = AppColors.myHomePlantPot);
    canvas.drawPath(pot, stroke);
  }

  @override
  bool shouldRepaint(MyHomeFurniturePainter oldDelegate) {
    return oldDelegate.id != id || oldDelegate.dragging != dragging;
  }
}
