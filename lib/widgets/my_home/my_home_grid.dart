import '../../models/my_home_furniture.dart';

/// One cell of the 8×8 My Home placement grid.
class MyHomeGridCell {
  const MyHomeGridCell(this.col, this.row);

  final int col;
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

/// Pure helpers for the 8×8 isometric placement grid.
///
/// Cells divide the draggable range [MyHomeFurniture.minCoord] ~
/// [MyHomeFurniture.maxCoord] along both [col] (u) and [row] (v).
class MyHomeGrid {
  const MyHomeGrid._();

  static const int gridSize = 8;

  static const double _span =
      MyHomeFurniture.maxCoord - MyHomeFurniture.minCoord;

  /// Width of one cell in normalized floor coordinates.
  static const double cellSize = _span / gridSize;

  static int _clampIndex(int index) => index.clamp(0, gridSize - 1);

  static double _centerOf(int index) =>
      MyHomeFurniture.minCoord + (_clampIndex(index) + 0.5) * cellSize;

  static double _edgeOf(int index) =>
      MyHomeFurniture.minCoord + index.clamp(0, gridSize) * cellSize;

  /// Center coordinates `(u, v)` of cell ([col], [row]).
  static ({double u, double v}) cellCenter(int col, int row) {
    return (u: _centerOf(col), v: _centerOf(row));
  }

  static int _indexOf(double value) {
    if (value.isNaN) return 0;
    final index = ((value - MyHomeFurniture.minCoord) / cellSize).floor();
    return _clampIndex(index);
  }

  /// Nearest grid cell to the floor coordinates ([u], [v]).
  static MyHomeGridCell snapToCell(double u, double v) {
    return MyHomeGridCell(_indexOf(u), _indexOf(v));
  }

  /// Coordinates of [edge] along one axis, for `edge` in `0..gridSize`.
  static double edgeCoord(int edge) => _edgeOf(edge);

  /// The four isometric diamond vertices `(u, v)` of cell ([col], [row]),
  /// ordered top, right, bottom, left.
  static List<({double u, double v})> cellDiamond(int col, int row) {
    final center = cellCenter(col, row);
    const half = cellSize / 2;
    return [
      (u: center.u, v: center.v - half),
      (u: center.u + half, v: center.v),
      (u: center.u, v: center.v + half),
      (u: center.u - half, v: center.v),
    ];
  }

  /// Whether another placed item already occupies [cell].
  static bool isOccupied(
    MyHomeGridCell cell, {
    required String movingId,
    required Iterable<MyHomeFurniture> placed,
  }) {
    for (final item in placed) {
      if (!item.placed || item.id == movingId) continue;
      if (snapToCell(item.u, item.v) == cell) return true;
    }
    return false;
  }
}
