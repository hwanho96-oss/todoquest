import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/my_home/my_home_camera.dart';
import 'package:todoquest/widgets/my_home/my_home_room_geometry.dart';

void main() {
  const viewport = Size(400, 800);
  final world = MyHomeRoomGeometry.worldSizeFor(viewport);
  const actorHeight = 128.0;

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

  test('floor coordinates reach down to the front wall', () {
    final room = MyHomeRoomGeometry(world, viewportSize: viewport);
    final front = room.floorPoint(0.5, 1);
    final back = room.floorPoint(0.5, 0);
    expect(front.dy, closeTo(room.frontWallTopY, 0.001));
    expect(front.dy, greaterThan(back.dy));
    expect(front.dy, lessThan(world.height));

    final below = room.floorCoords(Offset(front.dx, world.height + 100));
    expect(below.v, closeTo(MyHomeFurniture.maxCoord, 0.0001));
    expect(room.floorPoint(below.u, below.v).dy, lessThanOrEqualTo(front.dy));
  });

  test('initial camera centers the character and stays inside the world', () {
    const foot = Offset(270, 540);
    final offset = MyHomeCameraFollow.centeredOn(
      foot: foot,
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
    );
    expect(offset.dx, closeTo(foot.dx - viewport.width / 2, 0.001));
    expect(
      offset.dy,
      closeTo(foot.dy - actorHeight / 2 - viewport.height / 2, 0.001),
    );

    final edge = MyHomeCameraFollow.centeredOn(
      foot: Offset.zero,
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
    );
    expect(edge, Offset.zero);
  });

  test('camera stays still while the foot is inside the dead zone', () {
    const current = Offset(40, 80);
    final foot = Offset(
      current.dx + viewport.width / 2,
      current.dy + viewport.height / 2,
    );
    final target = MyHomeCameraFollow.targetFor(
      current: current,
      foot: foot,
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
      drawerOpen: false,
    );
    expect(target, current);
  });

  test('camera target follows the foot outside the dead zone', () {
    const current = Offset(0, 80);
    final marginX = viewport.width * AppSpacing.myHomeCameraDeadZoneFactor;
    final marginY = viewport.height * AppSpacing.myHomeCameraDeadZoneFactor;
    final foot = Offset(
      current.dx + viewport.width - marginX + 20,
      current.dy + viewport.height - marginY + 20,
    );

    final target = MyHomeCameraFollow.targetFor(
      current: current,
      foot: foot,
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
      drawerOpen: false,
    );
    expect(target.dx, closeTo(foot.dx - (viewport.width - marginX), 0.001));
    expect(target.dy, closeTo(foot.dy - (viewport.height - marginY), 0.001));
  });

  test('camera offset is clamped to the world bounds', () {
    final maxX = world.width - viewport.width;
    final maxY = world.height - viewport.height;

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

    final target = MyHomeCameraFollow.targetFor(
      current: Offset(maxX, maxY),
      foot: Offset(world.width, world.height),
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
      drawerOpen: false,
    );
    expect(target.dx, lessThanOrEqualTo(maxX));
    expect(target.dy, lessThanOrEqualTo(maxY));
  });

  test('open drawer moves the view so the character stays above it', () {
    const current = Offset(40, 80);
    const foot = Offset(270, 700);
    final target = MyHomeCameraFollow.targetFor(
      current: current,
      foot: foot,
      actorHeight: actorHeight,
      world: world,
      viewport: viewport,
      drawerOpen: true,
    );
    final screenFootY = foot.dy - target.dy;
    final drawerTop =
        viewport.height * (1 - AppSpacing.myHomeDrawerHeightFactor);
    expect(screenFootY, lessThan(drawerTop));

    final next = MyHomeCameraFollow.smooth(
      current,
      target,
      const Duration(milliseconds: 100),
    );
    expect(next.dy, greaterThan(current.dy));
    expect(next.dy, lessThan(target.dy));
  });
}
