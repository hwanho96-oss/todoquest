import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/theme/app_colors.dart';
import 'package:todoquest/models/my_home_furniture.dart';
import 'package:todoquest/theme/art_assets.dart';
import 'package:todoquest/widgets/my_home/my_home_carry_sway.dart';
import 'package:todoquest/widgets/my_home/my_home_furniture_view.dart';
import 'package:todoquest/widgets/my_home/my_home_grid.dart';
import 'package:todoquest/widgets/my_home/my_home_room_geometry.dart';
import 'package:todoquest/widgets/my_home/my_home_wardrobe_card.dart';
import 'package:todoquest/widgets/my_home/my_home_wardrobe_overlay.dart';

import 'test_helpers.dart';

void main() {
  test('wall-edge cells with col < 0 or row < 0 are not safe', () {
    for (final size in [const Size(402, 874), const Size(542.7, 1179.9)]) {
      final room = MyHomeRoomGeometry(size);
      final grid = MyHomeGrid(room);
      for (var i = -MyHomeGrid.searchRange; i <= MyHomeGrid.searchRange; i++) {
        expect(grid.isSafe(-1, i), isFalse, reason: '(-1, $i) at $size');
        expect(grid.isSafe(i, -1), isFalse, reason: '($i, -1) at $size');
        expect(grid.isSafe(-3, -2), isFalse);
      }
      expect(grid.isSafe(0, 0), isTrue);
      for (var col = 0; col <= MyHomeGrid.searchRange; col++) {
        for (var row = 0; row <= MyHomeGrid.searchRange; row++) {
          if (!grid.isSafe(col, row)) continue;
          for (final vertex in grid.cellVertices(col, row)) {
            expect(vertex.dx, inInclusiveRange(-0.5, size.width + 0.5));
            expect(
              vertex.dy,
              greaterThanOrEqualTo(room.floorBoundaryY(vertex.dx) - 0.5),
            );
            expect(vertex.dy, lessThanOrEqualTo(room.frontWallTopY + 0.5));
          }
        }
      }
    }
  });
  test('wardrobe and weapon rack occupy multiple tiles and stay wall-safe', () {
    final grid = MyHomeGrid(const MyHomeRoomGeometry(Size(402, 874)));
    const a = MyHomeGridCell(1, 1);
    final ws = MyHomeFurnitureSpec.of('wardrobe');
    final rs = MyHomeFurnitureSpec.of('weapon_rack');
    expect([ws.gridCols, ws.gridRows, rs.gridCols, rs.gridRows], [1, 2, 2, 1]);
    expect(grid.occupiedCells(a, furnitureId: 'wardrobe'), [
      a,
      const MyHomeGridCell(1, 2),
    ]);
    expect(grid.occupiedCells(a, furnitureId: 'weapon_rack'), [
      a,
      const MyHomeGridCell(2, 1),
    ]);
    final front = grid.footprintFrontPoint(a, furnitureId: 'wardrobe');
    expect(front, grid.pointAt(2, 3));
    expect(grid.isSafe(-1, 0, furnitureId: 'wardrobe'), isFalse);
    expect(grid.isSafe(0, -1, furnitureId: 'weapon_rack'), isFalse);
    expect(grid.isSafe(0, 0, furnitureId: 'wardrobe'), isTrue);
    expect(grid.isSafe(0, 0, furnitureId: 'weapon_rack'), isTrue);
    var edgeRejected = 0;
    const ids = ['wardrobe', 'weapon_rack'];
    for (var c = 0; c <= MyHomeGrid.searchRange; c++) {
      for (var r = 0; r <= MyHomeGrid.searchRange; r++) {
        for (final id in ids) {
          final anchor = MyHomeGridCell(c, r);
          final cells = grid.occupiedCells(anchor, furnitureId: id);
          final fits = cells.every((cell) => grid.isSafe(cell.col, cell.row));
          expect(grid.isSafe(c, r, furnitureId: id), fits);
          if (!fits && grid.isSafe(c, r)) edgeRejected++;
        }
      }
    }
    expect(edgeRejected, greaterThan(0));
    for (final item in MyHomeFurniture.defaultCatalog()) {
      if (!ids.contains(item.id)) continue;
      final placed = [item];
      final at = grid.snapToCell(item.u, item.v, furnitureId: item.id);
      final extra = grid.occupiedCells(at, furnitureId: item.id)[1];
      expect(grid.isOccupied(extra, movingId: 'chair', placed: placed), isTrue);
      expect(grid.isOccupied(at, movingId: item.id, placed: placed), isFalse);
    }
  });
  testWidgets('my home wardrobe overlay shows folder tabs and filters', (
    tester,
  ) async {
    await pumpShopApp(tester);
    await openWardrobe(tester);
    expect(find.byType(WardrobeOverlay), findsOneWidget);
    expect(find.text('My Clothes'), findsOneWidget);
    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Bottoms'), findsOneWidget);
    expect(find.text('Weapons'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Owned'), findsWidgets);
    expect(find.text('Not Owned'), findsOneWidget);
    expect(find.text('My Clothes 0'), findsOneWidget);
    expect(find.text('Backgrounds'), findsNothing);
    expect(find.text('Gold'), findsNothing);
    expect(find.textContaining('Light'), findsWidgets);
    expect(
      find.byKey(const ValueKey('my_home_wardrobe_close')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                AppColors.myHomeWardrobePanel,
      ),
      findsWidgets,
    );
    await tester.tap(find.text('Tops'));
    await pumpFrames(tester);
    expect(find.text('Tops 3'), findsOneWidget);
    expect(find.byType(MyHomeWardrobeCard), findsNWidgets(3));
    await tester.tap(find.text('Owned'));
    await pumpFrames(tester);
    expect(find.byType(MyHomeWardrobeCard), findsNothing);
    expect(find.text('Tops 0'), findsOneWidget);
    await tester.tap(find.text('Not Owned'));
    await pumpFrames(tester);
    expect(find.byType(MyHomeWardrobeCard), findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('my_home_wardrobe_close')));
    await pumpFrames(tester);
    expect(find.text('My Clothes'), findsNothing);
    final wardrobe = find.byWidgetPredicate(
      (widget) =>
          widget is MyHomeFurnitureView && widget.furniture.id == 'wardrobe',
    );
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isFalse);
  });
  testWidgets('moved wardrobe still opens the wardrobe drawer when tapped', (
    tester,
  ) async {
    await pumpShopApp(
      tester,
      beforePump: (state) => state.moveFurniture('wardrobe', 0.55, 0.78),
    );
    await tester.tap(find.byTooltip('My Home'));
    await pumpFrames(tester);
    final wardrobe = find.byWidgetPredicate(
      (widget) =>
          widget is MyHomeFurnitureView &&
          widget.furniture.id == 'wardrobe' &&
          (widget.furniture.u - 0.55).abs() < 0.0001 &&
          (widget.furniture.v - 0.78).abs() < 0.0001,
    );
    expect(wardrobe, findsOneWidget);
    expect(find.text('Tops'), findsNothing);
    await tester.tap(wardrobe);
    await tester.pump();
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isTrue);
    expect(find.text('Tops'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await pumpFrames(tester);
    expect(find.text('My Clothes'), findsOneWidget);
    expect(find.text('Tops'), findsOneWidget);
    expect(find.text('Bottoms'), findsOneWidget);
    expect(find.byType(MyHomeWardrobeTabs), findsOneWidget);
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isTrue);
    await tester.tapAt(const Offset(20, 140));
    await pumpFrames(tester);
    expect(find.text('My Clothes'), findsNothing);
    expect(tester.widget<MyHomeFurnitureView>(wardrobe).wardrobeOpen, isFalse);
  });
  testWidgets('item card opens detail popup with Buy and closes on X', (
    tester,
  ) async {
    await pumpShopApp(tester);
    await openWardrobe(tester);
    await tester.tap(find.text('Tops'));
    await pumpFrames(tester);
    await tester.tap(find.byType(MyHomeWardrobeCard).first);
    await pumpFrames(tester);
    expect(find.text('Buy'), findsOneWidget);
    expect(find.text('Item details'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester);
    expect(find.text('Buy'), findsNothing);
    expect(find.text('Item details'), findsNothing);
  });
  testWidgets('tapping the weapon rack opens the weapon shop overlay', (
    tester,
  ) async {
    await pumpShopApp(tester);
    await tester.tap(find.byTooltip('My Home'));
    await pumpFrames(tester);
    await tapWeaponRack(tester);
    expect(find.text('Weapon Shop'), findsOneWidget);
    for (final label in ['All', 'Sword', 'Staff', 'Sale', 'Shop']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text("Today's Deals"), findsOneWidget);
    expect(find.text('Level Unlock Weapons'), findsOneWidget);
    expect(find.text('Steel Sword'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);
    expect(find.text('Gold'), findsNothing);
    expect(find.textContaining('Light'), findsWidgets);
    await tester.tap(find.text('Sword'));
    await pumpFrames(tester);
    expect(find.byKey(const ValueKey('weapon_shop_weapon_bow')), findsNothing);
    expect(find.text('Steel Sword'), findsOneWidget);
    expect(find.text('Magic Staff'), findsNothing);
    await tester.tap(find.text('All'));
    await tester.tap(
      find.byKey(const ValueKey('my_home_weapon_shop_mode_owned')),
    );
    await pumpFrames(tester);
    expect(find.text('Level Unlock Weapons'), findsNothing);
    expect(find.text('Steel Sword'), findsNothing);
    expect(
      find.byKey(const ValueKey('weapon_shop_weapon_staff')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const ValueKey('my_home_weapon_shop_mode_shop')),
    );
    await pumpFrames(tester);
    await tester.tap(find.byKey(const ValueKey('weapon_shop_weapon_staff')));
    await pumpFrames(tester);
    expect(find.text('Item details'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester);
    await tester.tap(find.byKey(const ValueKey('my_home_weapon_shop_close')));
    await pumpFrames(tester);
    expect(find.text('Weapon Shop'), findsNothing);
    await tapWeaponRack(tester);
    expect(find.text('Weapon Shop'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await pumpFrames(tester);
    expect(find.text('Weapon Shop'), findsNothing);
  });
  testWidgets('owned weapon opens level-up view, upgrades, and returns', (
    tester,
  ) async {
    final state = await pumpShopApp(
      tester,
      beforePump: (state) async {
        await state.awardGold(200);
        await state.buyItem('weapon_wood_sword');
      },
    );
    await tester.tap(find.byTooltip('My Home'));
    await pumpFrames(tester);
    await tapWeaponRack(tester);
    final before = state.gold;
    await tester.tap(
      find.byKey(const ValueKey('weapon_shop_weapon_wood_sword')),
    );
    await pumpFrames(tester);
    expect(find.text('Item details'), findsNothing);
    expect(
      find.byKey(const ValueKey('my_home_weapon_levelup')),
      findsOneWidget,
    );
    expect(find.text('Weapon Level Up'), findsOneWidget);
    expect(find.text('Lv.1'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('my_home_weapon_levelup_button')),
    );
    await pumpFrames(tester);
    expect(state.weaponLevel('weapon_wood_sword'), 2);
    expect(state.gold, before - 40);
    expect(find.text('Lv.2'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('my_home_weapon_levelup_back')));
    await pumpFrames(tester);
    expect(find.text('Weapon Level Up'), findsNothing);
    expect(find.text("Today's Deals"), findsOneWidget);
    expect(find.text('Lv.2 · Upgrade ↑'), findsOneWidget);
  });
  testWidgets('buying and equipping a sword does not throw', (tester) async {
    await pumpShopApp(tester, beforePump: (state) => state.awardGold(200));
    await openWardrobe(tester);
    expect(characterLayerPaths(tester), [
      ArtAssets.heroMaleIdlePath,
      ArtAssets.heroWeaponSwordPath,
      ArtAssets.heroFistSwordMalePath,
    ]);
    expect(find.byType(MyHomeGroundShadow), findsOneWidget);
    await tester.tap(find.text('Weapons'));
    await pumpFrames(tester);
    await tester.tap(find.byType(MyHomeWardrobeCard).first);
    await pumpFrames(tester);
    expect(find.text('Wooden Sword'), findsWidgets);
    await tester.tap(find.text('Buy'));
    await pumpFrames(tester);
    await tester.tap(find.text('Equip'));
    await pumpFrames(tester);
    expect(characterLayerPaths(tester), [
      ArtAssets.heroMaleIdlePath,
      ArtAssets.heroWeaponSwordPath,
      ArtAssets.heroFistSwordMalePath,
    ]);
    expect(find.byType(MyHomeGroundShadow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
