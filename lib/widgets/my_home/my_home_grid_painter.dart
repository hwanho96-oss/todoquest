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
            furnitureId: state.id,
            overlapping: state.overlapping,
          ),
        ),
      ),
    );
  }
}

/// Paints isometric grid lines parallel to the walls and highlights [target].
class MyHomeGridPainter extends CustomPainter {
  const MyHomeGridPainter({
    required this.room,
    required this.target,
    required this.furnitureId,
    required this.overlapping,
  });

  final MyHomeRoomGeometry room;
  final MyHomeGridCell target;
  final String furnitureId;
  final bool overlapping;

  Path _cell(MyHomeGrid grid, int col, int row) {
    final vertices = grid.cellVertices(col, row);
    final path = Path()..moveTo(vertices.first.dx, vertices.first.dy);
    for (final vertex in vertices.skip(1)) {
      path.lineTo(vertex.dx, vertex.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final grid = MyHomeGrid(room);
    const range = MyHomeGrid.searchRange;
    final line = Paint()
      ..color = AppColors.myHomeGridLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeGridLineWidth;

    canvas.save();
    canvas.clipPath(grid.floorPolygon());
    for (var i = -range; i <= range; i++) {
      final alongLeftStart = grid.pointAt(-range.toDouble(), i.toDouble());
      final alongLeftEnd = grid.pointAt(range.toDouble(), i.toDouble());
      canvas.drawLine(alongLeftStart, alongLeftEnd, line);

      final alongRightStart = grid.pointAt(i.toDouble(), -range.toDouble());
      final alongRightEnd = grid.pointAt(i.toDouble(), range.toDouble());
      canvas.drawLine(alongRightStart, alongRightEnd, line);
    }

    final fill = overlapping
        ? AppColors.myHomeGridBlockedFill
        : AppColors.myHomeGridValidFill;
    final border = overlapping
        ? AppColors.myHomeGridBlockedBorder
        : AppColors.myHomeDragHighlight;
    final borderPaint = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.myHomeGridHighlightWidth;
    for (final cell in grid.occupiedCells(target, furnitureId: furnitureId)) {
      final highlight = _cell(grid, cell.col, cell.row);
      canvas.drawPath(highlight, Paint()..color = fill);
      canvas.drawPath(highlight, borderPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MyHomeGridPainter oldDelegate) {
    return oldDelegate.target != target ||
        oldDelegate.furnitureId != furnitureId ||
        oldDelegate.overlapping != overlapping ||
        oldDelegate.room.size != room.size ||
        oldDelegate.room.viewportSize != room.viewportSize;
  }
}
