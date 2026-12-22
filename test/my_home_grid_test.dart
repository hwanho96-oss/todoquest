import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/widgets/my_home/my_home_grid.dart';
import 'package:todoquest/widgets/my_home/my_home_room_geometry.dart';

void main() {
  const room = MyHomeRoomGeometry(Size(542.7, 1179.9));
  final grid = MyHomeGrid(room);

  double cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;

  test('basis vectors are parallel to the left and right walls', () {
    final left = room.leftWallBottom - room.corner;
    final right = room.rightWallBottom - room.corner;
    expect(cross(grid.e1, left).abs(), lessThan(1e-6));
    expect(cross(grid.e2, right).abs(), lessThan(1e-6));
    expect(
      grid.e1 * MyHomeGrid.leftWallSteps.toDouble(),
      offsetMoreOrLessEquals(left, epsilon: 1e-6),
    );
    expect(
      grid.e2 * MyHomeGrid.rightWallSteps.toDouble(),
      offsetMoreOrLessEquals(right, epsilon: 1e-6),
    );
    expect(grid.origin, room.corner);
  });

  test('inverse basis recovers grid coordinates of screen points', () {
    for (final ix in [-2.0, 0.0, 1.5, 4.0]) {
      for (final iy in [-1.0, 0.25, 3.0]) {
        final coords = grid.gridCoords(grid.pointAt(ix, iy));
        expect(coords.ix, closeTo(ix, 1e-6));
        expect(coords.iy, closeTo(iy, 1e-6));
      }
    }
  });

  test('cell vertices form a parallelogram along the basis vectors', () {
    final vertices = grid.cellVertices(2, 3);
    expect(vertices, hasLength(4));
    expect(vertices[0], offsetMoreOrLessEquals(grid.pointAt(2, 3)));
    expect(vertices[1] - vertices[0], offsetMoreOrLessEquals(grid.e1));
    expect(vertices[3] - vertices[0], offsetMoreOrLessEquals(grid.e2));
    expect(vertices[2] - vertices[1], offsetMoreOrLessEquals(grid.e2));
  });

  test('snapping returns the safe cell center in floor coordinates', () {
    var checked = 0;
    for (
      var col = -MyHomeGrid.searchRange;
      col <= MyHomeGrid.searchRange;
      col++
    ) {
      for (
        var row = -MyHomeGrid.searchRange;
        row <= MyHomeGrid.searchRange;
        row++
      ) {
        if (!grid.isSafe(col, row)) continue;
        checked++;
        final center = grid.cellCenterPoint(col, row);
        final near = center + grid.e1 * 0.3 - grid.e2 * 0.2;
        expect(grid.snapPoint(near), MyHomeGridCell(col, row));

        final saved = grid.cellCenter(col, row);
        expect(
          room.floorPoint(saved.u, saved.v),
          offsetMoreOrLessEquals(center, epsilon: 0.5),
        );
        expect(grid.snapToCell(saved.u, saved.v), MyHomeGridCell(col, row));
        expect(
          saved.u,
          inInclusiveRange(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
        );
        expect(
          saved.v,
          inInclusiveRange(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
        );
      }
    }
    expect(checked, greaterThan(0));
  });

  test('points outside the floor snap to a safe cell', () {
    for (final point in [
      const Offset(-500, -500),
      const Offset(2000, 3000),
      room.corner,
      Offset(room.size.width / 2, 0),
    ]) {
      final cell = grid.snapPoint(point);
      expect(grid.isSafe(cell.col, cell.row), isTrue);
      final saved = grid.cellCenter(cell.col, cell.row);
      expect(
        saved.u,
        inInclusiveRange(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
      );
      expect(
        saved.v,
        inInclusiveRange(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
      );
    }
  });

  test('overlap ignores the moving item and unplaced furniture', () {
    const placed = [
      MyHomeFurniture(id: 'chair', name: '의자', placed: true, u: 0.68, v: 0.30),
      MyHomeFurniture(id: 'sofa', name: '소파', placed: true, u: 0.30, v: 0.62),
      MyHomeFurniture(id: 'tv', name: 'TV', placed: false, u: 0.24, v: 0.28),
    ];
    final chairCell = grid.snapToCell(0.68, 0.30);
    final sofaCell = grid.snapToCell(0.30, 0.62);
    final tvCell = grid.snapToCell(0.24, 0.28);

    expect(
      grid.isOccupied(chairCell, movingId: 'sofa', placed: placed),
      isTrue,
    );
    expect(
      grid.isOccupied(chairCell, movingId: 'chair', placed: placed),
      isFalse,
    );
    expect(
      grid.isOccupied(sofaCell, movingId: 'chair', placed: placed),
      isTrue,
    );
    if (tvCell != chairCell && tvCell != sofaCell) {
      expect(
        grid.isOccupied(tvCell, movingId: 'chair', placed: placed),
        isFalse,
      );
    }
  });
}
