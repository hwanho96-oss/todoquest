import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'my_home_room_geometry.dart';

/// Draws the temporary three-sided My Home room: two walls, floor, window,
/// and the wardrobe in its closed or open shape.
class MyHomeRoomPainter extends CustomPainter {
  const MyHomeRoomPainter({
    required this.colors,
    required this.wardrobeOpen,
    this.viewportSize,
  });

  final MyHomeThemeColors colors;
  final bool wardrobeOpen;
  final Size? viewportSize;

  @override
  void paint(Canvas canvas, Size size) {
    final room = MyHomeRoomGeometry(size, viewportSize: viewportSize);
    final stroke = Paint()
      ..color = AppColors.myHomeOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeOutlineWidth
      ..strokeJoin = StrokeJoin.round;

    final corner = room.corner;
    final leftWall = Path()
      ..moveTo(0, 0)
      ..lineTo(corner.dx, 0)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(0, room.leftWallBottomY)
      ..close();
    final rightWall = Path()
      ..moveTo(corner.dx, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, room.rightWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..close();
    final floor = Path()
      ..moveTo(0, room.leftWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(size.width, room.rightWallBottomY)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Cover the canvas with the floor so the old floor-edge color stays hidden.
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.floor);
    canvas.drawPath(leftWall, Paint()..color = colors.leftWall);
    canvas.drawPath(rightWall, Paint()..color = colors.rightWall);
    canvas.drawPath(floor, Paint()..color = colors.floor);

    // Only the seams between the left wall, right wall, and floor.
    final seams = Path()
      ..moveTo(corner.dx, 0)
      ..lineTo(corner.dx, corner.dy)
      ..moveTo(0, room.leftWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(size.width, room.rightWallBottomY);
    canvas.drawPath(seams, stroke);

    _paintFrontWall(canvas, size, room, stroke);
    _paintWindow(canvas, size, room, stroke);
    _paintWardrobe(canvas, room.wardrobeRect, stroke);
  }

  /// Low front wall along the bottom of the floor, visible when the camera
  /// moves down.
  void _paintFrontWall(
    Canvas canvas,
    Size size,
    MyHomeRoomGeometry room,
    Paint stroke,
  ) {
    final top = room.frontWallTopY;
    final band = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(band, Paint()..color = colors.floorEdge);
    final railHeight = (size.height - top) * 0.28;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, top + railHeight),
      Paint()..color = colors.leftWall,
    );
    canvas.drawLine(Offset(0, top), Offset(size.width, top), stroke);
    canvas.drawLine(
      Offset(0, top + railHeight),
      Offset(size.width, top + railHeight),
      stroke,
    );
  }

  void _paintWindow(
    Canvas canvas,
    Size size,
    MyHomeRoomGeometry room,
    Paint stroke,
  ) {
    // Window follows the left wall slope.
    final topY = size.height * 0.10;
    final bottomY = size.height * 0.25;
    final leftX = size.width * 0.09;
    final rightX = size.width * 0.36;
    double slope(double x) => room.floorBoundaryY(x) - room.leftWallBottomY;
    final window = Path()
      ..moveTo(leftX, topY + slope(leftX))
      ..lineTo(rightX, topY + slope(rightX))
      ..lineTo(rightX, bottomY + slope(rightX))
      ..lineTo(leftX, bottomY + slope(leftX))
      ..close();

    canvas.drawPath(
      window,
      Paint()
        ..color = AppColors.myHomeWindowFrame
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSpacing.myHomeOutlineWidth * 4,
    );
    canvas.drawPath(window, Paint()..color = AppColors.myHomeWindowSky);
    canvas.save();
    canvas.clipPath(window);
    final cloud = Paint()..color = AppColors.myHomeWindowCloud;
    final midX = (leftX + rightX) / 2;
    final midY = (topY + bottomY) / 2 + slope(midX);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(midX, midY),
        width: (rightX - leftX) * 0.55,
        height: (bottomY - topY) * 0.32,
      ),
      cloud,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          midX + (rightX - leftX) * 0.18,
          midY - (bottomY - topY) * 0.08,
        ),
        width: (rightX - leftX) * 0.35,
        height: (bottomY - topY) * 0.28,
      ),
      cloud,
    );
    canvas.restore();
    canvas.drawPath(window, stroke);
    canvas.drawLine(
      Offset(midX, topY + slope(midX)),
      Offset(midX, bottomY + slope(midX)),
      stroke,
    );
  }

  void _paintWardrobe(Canvas canvas, Rect rect, Paint stroke) {
    final body = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(AppSpacing.radiusSm),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.myHomeWardrobe);
    canvas.drawRRect(body, stroke);

    if (!wardrobeOpen) {
      final middle = rect.center.dx;
      canvas.drawLine(
        Offset(middle, rect.top),
        Offset(middle, rect.bottom),
        stroke,
      );
      final knob = Paint()..color = AppColors.myHomeWardrobeDark;
      final knobRadius = rect.width * 0.035;
      canvas.drawCircle(
        Offset(middle - rect.width * 0.08, rect.center.dy),
        knobRadius,
        knob,
      );
      canvas.drawCircle(
        Offset(middle + rect.width * 0.08, rect.center.dy),
        knobRadius,
        knob,
      );
      return;
    }

    final inner = rect.deflate(rect.width * 0.08);
    canvas.drawRect(inner, Paint()..color = AppColors.myHomeWardrobeDark);
    canvas.drawLine(
      Offset(inner.left, inner.top + inner.height * 0.28),
      Offset(inner.right, inner.top + inner.height * 0.28),
      Paint()
        ..color = AppColors.myHomeWardrobeDoor
        ..strokeWidth = AppSpacing.myHomeOutlineWidth,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        inner.left + inner.width * 0.3,
        inner.top + inner.height * 0.36,
        inner.width * 0.4,
        inner.height * 0.48,
      ),
      Paint()..color = AppColors.myHomeSofa,
    );

    final doorWidth = rect.width * 0.42;
    final leftDoor = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.left - doorWidth, rect.top + rect.height * 0.06)
      ..lineTo(rect.left - doorWidth, rect.bottom + rect.height * 0.06)
      ..lineTo(rect.left, rect.bottom)
      ..close();
    final rightDoor = Path()
      ..moveTo(rect.right, rect.top)
      ..lineTo(rect.right + doorWidth, rect.top + rect.height * 0.06)
      ..lineTo(rect.right + doorWidth, rect.bottom + rect.height * 0.06)
      ..lineTo(rect.right, rect.bottom)
      ..close();
    final doorPaint = Paint()..color = AppColors.myHomeWardrobeDoor;
    canvas.drawPath(leftDoor, doorPaint);
    canvas.drawPath(rightDoor, doorPaint);
    canvas.drawPath(leftDoor, stroke);
    canvas.drawPath(rightDoor, stroke);
  }

  @override
  bool shouldRepaint(MyHomeRoomPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.wardrobeOpen != wardrobeOpen ||
        oldDelegate.viewportSize != viewportSize;
  }
}
