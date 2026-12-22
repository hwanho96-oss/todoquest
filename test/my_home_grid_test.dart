import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/widgets/my_home/my_home_grid.dart';

void main() {
  test('cellCenter and snapToCell round trip for every cell', () {
    expect(MyHomeGrid.gridSize, 8);
    for (var col = 0; col < MyHomeGrid.gridSize; col++) {
      for (var row = 0; row < MyHomeGrid.gridSize; row++) {
        final center = MyHomeGrid.cellCenter(col, row);
        expect(
          MyHomeGrid.snapToCell(center.u, center.v),
          MyHomeGridCell(col, row),
        );
      }
    }
  });

  test('snapping clamps coordinates to minCoord ~ maxCoord cells', () {
    expect(MyHomeGrid.snapToCell(-5, -5), const MyHomeGridCell(0, 0));
    expect(MyHomeGrid.snapToCell(5, 5), const MyHomeGridCell(7, 7));
    expect(
      MyHomeGrid.snapToCell(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
      const MyHomeGridCell(0, 7),
    );
    expect(
      MyHomeGrid.snapToCell(MyHomeFurniture.maxCoord, MyHomeFurniture.minCoord),
      const MyHomeGridCell(7, 0),
    );

    for (final index in [-3, 0, 7, 12]) {
      final center = MyHomeGrid.cellCenter(index, index);
      expect(center.u, greaterThanOrEqualTo(MyHomeFurniture.minCoord));
      expect(center.u, lessThanOrEqualTo(MyHomeFurniture.maxCoord));
      expect(center.v, greaterThanOrEqualTo(MyHomeFurniture.minCoord));
      expect(center.v, lessThanOrEqualTo(MyHomeFurniture.maxCoord));
    }
    expect(MyHomeGrid.cellCenter(-3, 12), MyHomeGrid.cellCenter(0, 7));
  });

  test('cell diamond has four vertices inside the floor range', () {
    final vertices = MyHomeGrid.cellDiamond(3, 4);
    expect(vertices, hasLength(4));
    final center = MyHomeGrid.cellCenter(3, 4);
    expect(vertices[0].u, closeTo(center.u, 1e-9));
    expect(vertices[0].v, lessThan(center.v));
    expect(vertices[1].u, greaterThan(center.u));
    expect(vertices[2].v, greaterThan(center.v));
    expect(vertices[3].u, lessThan(center.u));
    for (final vertex in vertices) {
      expect(
        vertex.u,
        inInclusiveRange(MyHomeFurniture.minCoord, MyHomeFurniture.maxCoord),
      );
      expect(
        vertex.v,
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
    final chairCell = MyHomeGrid.snapToCell(0.68, 0.30);
    final sofaCell = MyHomeGrid.snapToCell(0.30, 0.62);
    final tvCell = MyHomeGrid.snapToCell(0.24, 0.28);

    expect(
      MyHomeGrid.isOccupied(chairCell, movingId: 'sofa', placed: placed),
      isTrue,
    );
    expect(
      MyHomeGrid.isOccupied(chairCell, movingId: 'chair', placed: placed),
      isFalse,
    );
    expect(
      MyHomeGrid.isOccupied(sofaCell, movingId: 'chair', placed: placed),
      isTrue,
    );
    expect(
      MyHomeGrid.isOccupied(tvCell, movingId: 'chair', placed: placed),
      isFalse,
    );
    expect(
      MyHomeGrid.isOccupied(
        const MyHomeGridCell(7, 7),
        movingId: 'chair',
        placed: placed,
      ),
      isFalse,
    );
  });
}
