import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/my_home/my_home_camera.dart';
import 'package:todoquest/widgets/my_home/my_home_room_geometry.dart';

void main() {
  const viewport = Size(400, 800);
  final world = MyHomeRoomGeometry.worldSizeFor(viewport);
  final maxX = world.width - viewport.width;
  final maxY = world.height - viewport.height;

  Offset target(double u, double v) {
    return MyHomeCameraFollow.targetFor(
      u: u,
      v: v,
      world: world,
      viewport: viewport,
    );
  }

  test('world is larger than the viewport and actors use viewport size', () {
    expect(world.width, closeTo(viewport.width * 1.35, 0.001));
    expect(world.height, closeTo(viewport.height * 1.35, 0.001));

    final room = MyHomeRoomGeometry(world, viewportSize: viewport);
    expect(
      room.actorWidth,
      closeTo(viewport.width * AppSpacing.myHomeActorWidthFactor, 0.001),
    );
    expect(
      room.actorHeight,
      closeTo(viewport.height * AppSpacing.myHomeActorHeightFactor, 0.001),
    );
  });

  test('floor coordinates reach down to the walkable floor end', () {
    final room = MyHomeRoomGeometry(world, viewportSize: viewport);
    final front = room.floorPoint(0.5, 1);
    final back = room.floorPoint(0.5, 0);
    expect(front.dy, closeTo(room.frontWallTopY, 0.001));
    expect(front.dy, greaterThan(back.dy));
    expect(front.dy, lessThan(world.height));
    expect(
      room.frontWallTopY,
      closeTo(world.height * MyHomeRoomGeometry.bottomBarTopFactor, 0.001),
    );

    final below = room.floorCoords(Offset(front.dx, world.height + 100));
    expect(below.v, closeTo(MyHomeFurniture.maxCoord, 0.0001));
    expect(room.floorPoint(below.u, below.v).dy, lessThanOrEqualTo(front.dy));
  });

  test('camera target reaches the top and left ends', () {
    expect(target(0.22, 0.22), Offset.zero);
    expect(target(0.08, 0.08), Offset.zero);
    expect(target(0.0, 0.0), Offset.zero);
  });

  test('camera target reaches the bottom and right ends', () {
    final end = target(0.78, 0.78);
    expect(end.dx, closeTo(maxX, 0.001));
    expect(end.dy, closeTo(maxY, 0.001));

    final far = target(0.92, 0.92);
    expect(far.dx, closeTo(maxX, 0.001));
    expect(far.dy, closeTo(maxY, 0.001));
  });

  test('camera target interpolates between the coordinate ends', () {
    final middle = target(0.5, 0.5);
    expect(middle.dx, closeTo(maxX / 2, 0.001));
    expect(middle.dy, closeTo(maxY / 2, 0.001));

    final quarter = target(0.22 + (0.78 - 0.22) * 0.25, 0.5);
    expect(quarter.dx, closeTo(maxX * 0.25, 0.001));
  });

  test('returning upward moves the camera target back to the top', () {
    final bottom = target(0.5, 0.86);
    final top = target(0.5, 0.18);
    expect(bottom.dy, closeTo(maxY, 0.001));
    expect(top.dy, 0);

    final next = MyHomeCameraFollow.smooth(
      bottom,
      top,
      const Duration(milliseconds: 100),
    );
    expect(next.dy, lessThan(bottom.dy));
    expect(next.dy, greaterThan(top.dy));
  });

  testWidgets('auto mode keeps the camera still and allows clamped panning', (
    tester,
  ) async {
    final key = GlobalKey<MyHomeCameraState>();
    Widget camera({required double u, required bool follow}) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: MyHomeCamera(
          key: key,
          viewportSize: viewport,
          worldSize: world,
          characterU: u,
          characterV: 0.5,
          followCharacter: follow,
          child: const SizedBox.expand(),
        ),
      );
    }

    await tester.pumpWidget(camera(u: 0.5, follow: true));
    await tester.pump(const Duration(seconds: 2));
    final followed = key.currentState!.offset;

    await tester.pumpWidget(camera(u: 0.5, follow: false));
    await tester.pumpWidget(camera(u: 0.9, follow: false));
    await tester.pump(const Duration(seconds: 2));
    expect(key.currentState!.offset, followed);

    key.currentState!.panBy(const Offset(-20, -10));
    await tester.pump();
    expect(
      key.currentState!.offset,
      offsetMoreOrLessEquals(followed + const Offset(20, 10), epsilon: 0.01),
    );

    key.currentState!.panBy(const Offset(-10000, -10000));
    await tester.pump();
    expect(key.currentState!.offset.dx, closeTo(maxX, 0.001));
    expect(key.currentState!.offset.dy, closeTo(maxY, 0.001));

    key.currentState!.panBy(const Offset(10000, 10000));
    await tester.pump();
    expect(key.currentState!.offset, Offset.zero);

    await tester.pumpWidget(camera(u: 0.5, follow: true));
    await tester.pump(const Duration(seconds: 3));
    expect(
      key.currentState!.offset,
      offsetMoreOrLessEquals(followed, epsilon: 0.1),
    );
  });

  test('camera offset is clamped to the world bounds', () {
    expect(
      MyHomeCameraFollow.clampOffset(const Offset(-50, -20), world, viewport),
      Offset.zero,
    );
    expect(
      MyHomeCameraFollow.clampOffset(
        Offset(maxX + 500, maxY + 500),
        world,
        viewport,
      ),
      Offset(maxX, maxY),
    );

    final beyond = target(2, 2);
    expect(beyond.dx, lessThanOrEqualTo(maxX));
    expect(beyond.dy, lessThanOrEqualTo(maxY));
    expect(beyond.dx, greaterThanOrEqualTo(0));
    expect(beyond.dy, greaterThanOrEqualTo(0));

    final negative = target(-1, -1);
    expect(negative, Offset.zero);
  });
}
