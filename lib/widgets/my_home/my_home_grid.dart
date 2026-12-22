import 'dart:ui';

import '../../models/my_home_furniture.dart';
import 'my_home_room_geometry.dart';

/// One cell of the My Home isometric placement grid.
class MyHomeGridCell {
  const MyHomeGridCell(this.col, this.row);

  /// Index along the left wall direction.
  final int col;

  /// Index along the right wall direction.
  final int row;

  @override
  bool operator ==(Object other) =>
      other is MyHomeGridCell && other.col == col && other.row == row;

  @override
  int get hashCode => Object.hash(col, row);

  @override
  String toString() => 'MyHomeGridCell($col, $row)';
}

/// Drag state reported by a furniture item while it is moved by long press.
class MyHomeFurnitureDragState {
  const MyHomeFurnitureDragState({
    required this.id,
    required this.dragging,
    required this.cell,
    required this.overlapping,
  });

  final String id;
  final bool dragging;
  final MyHomeGridCell cell;
  final bool overlapping;
}

/// Isometric grid whose axes run parallel to the two My Home walls.
///
/// The origin is the room corner. [e1] follows the left wall and [e2] follows
/// the right wall, so every cell is a parallelogram aligned with the walls.
class MyHomeGrid {
  MyHomeGrid(this.room)
    : origin = room.corner,
      e1 = (room.leftWallBottom - room.corner) / leftWallSteps.toDouble(),
      e2 = (room.rightWallBottom - room.corner) / rightWallSteps.toDouble();

  /// Tiles from the corner to the bottom of the left wall.
  static const int leftWallSteps = 6;

  /// Tiles from the corner to the bottom of the right wall.
  static const int rightWallSteps = 4;

  /// Index range scanned when drawing lines and finding safe cells.
  static const int searchRange = 40;

  final MyHomeRoomGeometry room;
  final Offset origin;
  final Offset e1;
  final Offset e2;

  double get _det => e1.dx * e2.dy - e1.dy * e2.dx;

  Offset pointAt(double ix, double iy) => origin + e1 * ix + e2 * iy;

  /// Grid coordinates of a screen [point], using the inverse basis matrix.
  ({double ix, double iy}) gridCoords(Offset point) {
    final d = point - origin;
    final det = _det;
    if (det.abs() < 1e-9) return (ix: 0, iy: 0);
    return (
      ix: (d.dx * e2.dy - d.dy * e2.dx) / det,
      iy: (e1.dx * d.dy - e1.dy * d.dx) / det,
    );
  }

  /// Screen center of cell ([col], [row]).
  Offset cellCenterPoint(int col, int row) => pointAt(col + 0.5, row + 0.5);

  /// Four screen vertices of cell ([col], [row]).
  List<Offset> cellVertices(int col, int row) => [
    pointAt(col.toDouble(), row.toDouble()),
    pointAt(col + 1.0, row.toDouble()),
    pointAt(col + 1.0, row + 1.0),
    pointAt(col.toDouble(), row + 1.0),
  ];

  /// Tolerance for vertices that lie exactly on a floor boundary.
  static const double _boundaryTolerance = 0.5;

  /// Cells occupied by furniture [furnitureId] anchored at [anchor].
  List<MyHomeGridCell> occupiedCells(
    MyHomeGridCell anchor, {
    String? furnitureId,
  }) {
    final spec = MyHomeFurnitureSpec.of(furnitureId ?? '');
    return [
      for (var dc = 0; dc < spec.gridCols; dc++)
        for (var dr = 0; dr < spec.gridRows; dr++)
          MyHomeGridCell(anchor.col + dc, anchor.row + dr),
    ];
  }

  /// Front floor vertex of the area occupied by furniture [furnitureId].
  Offset footprintFrontPoint(MyHomeGridCell anchor, {String? furnitureId}) {
    final spec = MyHomeFurnitureSpec.of(furnitureId ?? '');
    return pointAt(
      (anchor.col + spec.gridCols).toDouble(),
      (anchor.row + spec.gridRows).toDouble(),
    );
  }

  /// Whether every cell occupied by furniture [furnitureId] anchored at
  /// ([col], [row]) lies inside the area where furniture can stand.
  ///
  /// Cells behind the room corner ([col] < 0 or [row] < 0) and cells whose
  /// vertices cross a wall or the front wall are not safe.
  bool isSafe(int col, int row, {String? furnitureId}) {
    for (final cell in occupiedCells(
      MyHomeGridCell(col, row),
      furnitureId: furnitureId,
    )) {
      if (!_cellOnFloor(cell.col, cell.row)) return false;
    }
    return true;
  }

  /// Whether one cell lies fully on the visible floor.
  bool _cellOnFloor(int col, int row) {
    if (col < 0 || row < 0) return false;
    for (final vertex in cellVertices(col, row)) {
      if (!_onFloor(vertex)) return false;
    }
    final center = cellCenterPoint(col, row);
    final coords = room.floorCoords(center);
    final restored = room.floorPoint(coords.u, coords.v);
    return (restored - center).distance < 0.5;
  }

  /// Whether [point] lies on the visible floor between the walls.
  bool _onFloor(Offset point) {
    const tolerance = _boundaryTolerance;
    if (point.dx < -tolerance || point.dx > room.size.width + tolerance) {
      return false;
    }
    if (point.dy < room.floorBoundaryY(point.dx) - tolerance) return false;
    return point.dy <= room.frontWallTopY + tolerance;
  }

  /// Floor coordinates `(u, v)` of the center of cell ([col], [row]).
  ({double u, double v}) cellCenter(int col, int row) {
    final coords = room.floorCoords(cellCenterPoint(col, row));
    return (
      u: MyHomeFurniture.clampCoord(coords.u),
      v: MyHomeFurniture.clampCoord(coords.v),
    );
  }

  /// Nearest cell to screen [point], moved to the closest safe cell if needed.
  MyHomeGridCell snapPoint(Offset point, {String? furnitureId}) {
    final coords = gridCoords(point);
    final col = coords.ix.floor();
    final row = coords.iy.floor();
    if (isSafe(col, row, furnitureId: furnitureId)) {
      return MyHomeGridCell(col, row);
    }

    MyHomeGridCell? best;
    var bestDistance = double.infinity;
    for (var i = -searchRange; i <= searchRange; i++) {
      for (var j = -searchRange; j <= searchRange; j++) {
        if (!isSafe(i, j, furnitureId: furnitureId)) continue;
        final distance = (cellCenterPoint(i, j) - point).distanceSquared;
        if (distance < bestDistance) {
          bestDistance = distance;
          best = MyHomeGridCell(i, j);
        }
      }
    }
    return best ?? MyHomeGridCell(col, row);
  }

  /// Nearest cell to floor coordinates ([u], [v]).
  MyHomeGridCell snapToCell(double u, double v, {String? furnitureId}) =>
      snapPoint(room.floorPoint(u, v), furnitureId: furnitureId);

  /// Whether another placed item overlaps the footprint of [movingId] at [cell].
  bool isOccupied(
    MyHomeGridCell cell, {
    required String movingId,
    required Iterable<MyHomeFurniture> placed,
  }) {
    final movingCells = occupiedCells(cell, furnitureId: movingId).toSet();
    for (final item in placed) {
      if (!item.placed || item.id == movingId) continue;
      final anchor = snapToCell(item.u, item.v, furnitureId: item.id);
      final otherCells = occupiedCells(anchor, furnitureId: item.id);
      if (otherCells.any(movingCells.contains)) return true;
    }
    return false;
  }

  /// Floor polygon used to clip grid lines to the visible floor.
  Path floorPolygon() {
    final size = room.size;
    final front = room.frontWallTopY;
    return Path()
      ..moveTo(room.leftWallBottom.dx, room.leftWallBottom.dy)
      ..lineTo(origin.dx, origin.dy)
      ..lineTo(room.rightWallBottom.dx, room.rightWallBottom.dy)
      ..lineTo(size.width, room.rightWallBottom.dy)
      ..lineTo(size.width, front)
      ..lineTo(0, front)
      ..lineTo(0, room.leftWallBottom.dy)
      ..close();
  }
}
