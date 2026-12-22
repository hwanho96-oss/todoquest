import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import 'my_home_grid.dart';
import 'my_home_room_geometry.dart';

/// Draws the My Home room: two plain walls, the floor, and the front baseboard.
class MyHomeRoomPainter extends CustomPainter {
  const MyHomeRoomPainter({required this.colors, this.viewportSize});

  final MyHomeThemeColors colors;
  final Size? viewportSize;

  @override
  void paint(Canvas canvas, Size size) {
    final room = MyHomeRoomGeometry(size, viewportSize: viewportSize);
    final stroke = Paint()
      ..color = colors.seam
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

    canvas.drawRect(Offset.zero & size, Paint()..color = colors.floor);
    canvas.drawPath(leftWall, Paint()..color = colors.leftWall);
    canvas.drawPath(rightWall, Paint()..color = colors.rightWall);
    canvas.drawPath(floor, Paint()..color = colors.floor);
    _paintPlanks(canvas, room);

    // Seams between the left wall, right wall, and floor.
    final seams = Path()
      ..moveTo(corner.dx, 0)
      ..lineTo(corner.dx, corner.dy)
      ..moveTo(0, room.leftWallBottomY)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(size.width, room.rightWallBottomY);
    canvas.drawPath(seams, stroke);

    _paintFrontWall(canvas, size, room);
  }

  /// Wood plank lines parallel to the left wall, clipped to the floor.
  void _paintPlanks(Canvas canvas, MyHomeRoomGeometry room) {
    final color = colors.plankLine;
    if (color == null) return;
    final grid = MyHomeGrid(room);
    const range = MyHomeGrid.searchRange;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomePlankLineWidth;
    canvas.save();
    canvas.clipPath(grid.floorPolygon());
    for (var i = -range; i <= range; i++) {
      final row = i * AppSpacing.myHomePlankSpacingCells;
      canvas.drawLine(
        grid.pointAt(-range.toDouble(), row),
        grid.pointAt(range.toDouble(), row),
        paint,
      );
    }
    canvas.restore();
  }

  /// Low front baseboard along the bottom of the floor.
  void _paintFrontWall(Canvas canvas, Size size, MyHomeRoomGeometry room) {
    final stroke = Paint()
      ..color = colors.baseboardOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeOutlineWidth;
    final top = room.frontWallTopY;
    final band = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(band, Paint()..color = colors.floorEdge);
    canvas.drawLine(Offset(0, top), Offset(size.width, top), stroke);
    canvas.drawLine(
      Offset(0, size.height - AppSpacing.myHomeOutlineWidth / 2),
      Offset(size.width, size.height - AppSpacing.myHomeOutlineWidth / 2),
      stroke,
    );
  }

  @override
  bool shouldRepaint(MyHomeRoomPainter oldDelegate) {
    return oldDelegate.colors.leftWall != colors.leftWall ||
        oldDelegate.colors.rightWall != colors.rightWall ||
        oldDelegate.colors.floor != colors.floor ||
        oldDelegate.colors.floorEdge != colors.floorEdge ||
        oldDelegate.colors.seam != colors.seam ||
        oldDelegate.colors.plankLine != colors.plankLine ||
        oldDelegate.viewportSize != viewportSize;
  }
}
