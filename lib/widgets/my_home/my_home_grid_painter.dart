import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'my_home_grid.dart';
import 'my_home_room_geometry.dart';

/// Floor grid shown only while a furniture item is being moved.
class MyHomeGridOverlay extends StatelessWidget {
  const MyHomeGridOverlay({super.key, required this.room, required this.drag});

  final MyHomeRoomGeometry room;
  final MyHomeFurnitureDragState? drag;

  @override
  Widget build(BuildContext context) {
    final state = drag;
    if (state == null || !state.dragging) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: MyHomeGridPainter(
            room: room,
            target: state.cell,
            overlapping: state.overlapping,
          ),
        ),
      ),
    );
  }
}

/// Paints faint 8×8 isometric diamond cells and highlights [target].
class MyHomeGridPainter extends CustomPainter {
  const MyHomeGridPainter({
    required this.room,
    required this.target,
    required this.overlapping,
  });

  final MyHomeRoomGeometry room;
  final MyHomeGridCell target;
  final bool overlapping;

  Path _diamond(int col, int row) {
    final vertices = MyHomeGrid.cellDiamond(col, row);
    final path = Path();
    for (var i = 0; i < vertices.length; i++) {
      final point = room.floorPoint(vertices[i].u, vertices[i].v);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.myHomeGridLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeGridLineWidth;
    for (var col = 0; col < MyHomeGrid.gridSize; col++) {
      for (var row = 0; row < MyHomeGrid.gridSize; row++) {
        canvas.drawPath(_diamond(col, row), line);
      }
    }

    final highlight = _diamond(target.col, target.row);
    final fill = overlapping
        ? AppColors.myHomeGridBlockedFill
        : AppColors.myHomeGridValidFill;
    final border = overlapping
        ? AppColors.myHomeGridBlockedBorder
        : AppColors.myHomeDragHighlight;
    canvas.drawPath(highlight, Paint()..color = fill);
    canvas.drawPath(
      highlight,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSpacing.myHomeGridHighlightWidth,
    );
  }

  @override
  bool shouldRepaint(MyHomeGridPainter oldDelegate) {
    return oldDelegate.target != target ||
        oldDelegate.overlapping != overlapping ||
        oldDelegate.room.size != room.size ||
        oldDelegate.room.viewportSize != room.viewportSize;
  }
}
