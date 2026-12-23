import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/theme/app_spacing.dart';
import 'package:todoquest/widgets/my_home/my_home_camera.dart';
import 'package:todoquest/widgets/my_home/my_home_character_actor.dart';
import 'package:todoquest/widgets/my_home/my_home_furniture_view.dart';
import 'package:todoquest/widgets/my_home/my_home_room_geometry.dart';
import 'package:todoquest/widgets/my_home/my_home_room_painter.dart';
import 'package:todoquest/widgets/my_home/my_home_zoom_controls.dart';

import 'test_helpers.dart';

void main() {
  const viewport = Size(400, 800);
  final world = MyHomeRoomGeometry.worldSizeFor(viewport);
  final minZoom = MyHomeCameraFollow.minZoomFor(world, viewport);

  group('camera math', () {
    test('minimum zoom fits the whole room in the viewport', () {
      expect(minZoom, closeTo(1 / 1.35, 0.0001));
      expect(world.width * minZoom, closeTo(viewport.width, 0.001));
      expect(world.height * minZoom, closeTo(viewport.height, 0.001));
    });

    test('zoom is clamped between the fill zoom and 1.5', () {
      expect(MyHomeCameraFollow.clampZoom(0.1, world, viewport), minZoom);
      expect(MyHomeCameraFollow.clampZoom(9, world, viewport), 1.5);
    });

    test('a room smaller than the viewport is centered', () {
      for (final offset in const [Offset(-900, -900), Offset(900, 900)]) {
        final centered = MyHomeCameraFollow.clampOffset(
          offset,
          world,
          viewport,
          zoom: minZoom,
        );
        final center = world.center(Offset.zero) * minZoom - centered;
        expect(
          center,
          offsetMoreOrLessEquals(viewport.center(Offset.zero), epsilon: 0.001),
        );
      }
    });

    test('a zoomed-in room never shows space outside it', () {
      Offset clamp(Offset offset) =>
          MyHomeCameraFollow.clampOffset(offset, world, viewport, zoom: 1.5);
      expect(clamp(const Offset(-10, -10)), Offset.zero);
      final end = clamp(const Offset(9999, 9999));
      expect(end.dx, closeTo(world.width * 1.5 - viewport.width, 0.001));
      expect(end.dy, closeTo(world.height * 1.5 - viewport.height, 0.001));
    });

    test('follow keeps the character above the bottom bar when zoomed in', () {
      final room = MyHomeRoomGeometry(world, viewportSize: viewport);
      const barTop = MyHomeRoomGeometry.bottomBarTopFactor;
      for (final u in const [0.1, 0.5, 0.9]) {
        for (final v in const [0.1, 0.22, 0.5, 0.7]) {
          final offset = MyHomeCameraFollow.targetFor(
            u: u,
            v: v,
            world: world,
            viewport: viewport,
            zoom: 1.5,
          );
          final foot = room.floorPoint(u, v) * 1.5 - offset;
          expect(foot.dx, inInclusiveRange(0, viewport.width));
          expect(foot.dy, inInclusiveRange(0, viewport.height * barTop));
        }
      }
    });

    test('zoom buttons stop at the default zoom', () {
      const step = AppSpacing.myHomeZoomButtonStep;
      expect(MyHomeZoomControls.nextZoom(1, step), 1.25);
      expect(MyHomeZoomControls.nextZoom(1.2, 1 / step), 1);
      expect(MyHomeZoomControls.nextZoom(0.796, step), 1);
    });
  });

  group('My Home screen', () {
    MyHomeCameraState camera(WidgetTester tester) =>
        tester.state<MyHomeCameraState>(find.byType(MyHomeCamera));

    Finder furniture(String id) => find.byWidgetPredicate(
      (w) => w is MyHomeFurnitureView && w.furniture.id == id,
    );

    RenderBox roomBox(WidgetTester tester) =>
        tester.renderObject<RenderBox>(find.byType(MyHomeRoomBackground));

    Future<void> openMyHome(WidgetTester tester) async {
      await tester.tap(find.byTooltip('My Home'));
      await pumpFrames(tester);
    }

    Future<void> showWholeRoom(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.fit_screen));
      await pumpFrames(tester, duration: const Duration(seconds: 3));
    }

    Future<void> scrollWheel(WidgetTester tester, Offset at, double dy) async {
      final mouse = TestPointer(9, PointerDeviceKind.mouse)..hover(at);
      await tester.sendEventToBinding(mouse.scroll(Offset(0, dy)));
      await tester.pump();
    }

    testWidgets('one button press shows the whole room centered', (
      tester,
    ) async {
      await pumpShopApp(tester);
      await openMyHome(tester);
      expect(camera(tester).zoom, 1);

      await showWholeRoom(tester);
      expect(camera(tester).zoom, camera(tester).minZoom);
      final box = roomBox(tester);
      final screen = tester.getRect(find.byType(MyHomeCamera));
      final topLeft = box.localToGlobal(Offset.zero);
      final bottomRight = box.localToGlobal(box.size.bottomRight(Offset.zero));
      final room = Rect.fromPoints(topLeft, bottomRight);
      expect(room.center, offsetMoreOrLessEquals(screen.center, epsilon: 0.01));
      expect(room.left, closeTo(screen.left, 0.5));
      expect(room.top, closeTo(screen.top, 0.5));
      expect(room.right, closeTo(screen.right, 0.5));
      expect(room.bottom, closeTo(screen.bottom, 0.5));

      await tester.tap(find.byIcon(Icons.add));
      await pumpFrames(tester, duration: const Duration(seconds: 3));
      expect(camera(tester).zoom, greaterThan(camera(tester).minZoom));
    });

    testWidgets('pinch keeps the room point under the fingers', (tester) async {
      await pumpShopApp(tester);
      await openMyHome(tester);
      const center = Offset(150, 560);
      final a = await tester.startGesture(
        center - const Offset(50, 0),
        pointer: 1,
      );
      final b = await tester.startGesture(
        center + const Offset(50, 0),
        pointer: 2,
      );
      Future<void> spread(double dx) async {
        await a.moveBy(Offset(-dx, 0));
        await b.moveBy(Offset(dx, 0));
        await tester.pump();
      }

      await spread(30);
      final before = roomBox(tester).globalToLocal(center);
      final zoom = camera(tester).zoom;
      await spread(10);
      expect(camera(tester).zoom, greaterThan(zoom));
      expect(
        roomBox(tester).globalToLocal(center),
        offsetMoreOrLessEquals(before, epsilon: 0.5),
      );
      await a.up();
      await b.up();
    });

    testWidgets('wheel zooms, but not while the drawer is open', (
      tester,
    ) async {
      await pumpShopApp(tester);
      await openMyHome(tester);
      await scrollWheel(tester, const Offset(150, 560), -100);
      final zoomed = camera(tester).zoom;
      expect(zoomed, greaterThan(1));

      await tester.tap(find.text('Decorate'));
      await pumpFrames(tester);
      await scrollWheel(tester, const Offset(150, 300), 100);
      expect(camera(tester).zoom, zoomed);
    });

    testWidgets('floor taps match the room when fully zoomed out', (
      tester,
    ) async {
      await pumpShopApp(tester);
      await openMyHome(tester);
      await showWholeRoom(tester);
      final actor = tester.widget<MyHomeCharacterActor>(
        find.byType(MyHomeCharacterActor),
      );
      final point = actor.room.floorPoint(0.3, 0.85);
      await tester.tapAt(roomBox(tester).localToGlobal(point));
      await tester.pump();
      expect(actor.controller.targetU, closeTo(0.3, 0.01));
      expect(actor.controller.targetV, closeTo(0.85, 0.01));
      await pumpFrames(tester, duration: const Duration(seconds: 2));
    });

    testWidgets('furniture drag follows the finger when zoomed out', (
      tester,
    ) async {
      final state = await pumpShopApp(tester);
      await openMyHome(tester);
      await showWholeRoom(tester);
      const id = MyHomeFurniture.weaponRackId;
      final finder = furniture(id);
      final view = tester.widget<MyHomeFurnitureView>(finder);
      final start = view.room.floorPoint(view.furniture.u, view.furniture.v);
      final zoom = camera(tester).zoom;
      final goal = view.room.floorPoint(0.4, 0.7);

      final gesture = await tester.startGesture(tester.getCenter(finder));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy((goal - start) * zoom);
      await tester.pump();
      expect(camera(tester).zoom, zoom);
      await gesture.up();
      await tester.pump();

      final moved = state.placedFurniture.firstWhere((f) => f.id == id);
      final end = view.room.floorPoint(moved.u, moved.v);
      // Within one grid cell of the finger.
      expect((end - goal).distance, lessThan(view.room.size.width / 8));
      await pumpFrames(tester);
    });

    testWidgets('weapon rack tap opens the shop when fully zoomed out', (
      tester,
    ) async {
      await pumpShopApp(tester);
      await openMyHome(tester);
      await showWholeRoom(tester);
      await tapWeaponRack(tester);
      final zoom = camera(tester).zoom;
      await scrollWheel(tester, const Offset(200, 100), -100);
      expect(camera(tester).zoom, zoom);
    });
  });
}
