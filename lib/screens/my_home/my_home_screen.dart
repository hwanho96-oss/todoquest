import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/my_home_furniture.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/my_home/my_home_auto_badge.dart';
import '../../widgets/my_home/my_home_camera.dart';
import '../../widgets/my_home/my_home_camera_gestures.dart';
import '../../widgets/my_home/my_home_character_actor.dart';
import '../../widgets/my_home/my_home_character_controller.dart';
import '../../widgets/my_home/my_home_diorama_frame.dart';
import '../../widgets/my_home/my_home_drawer.dart';
import '../../widgets/my_home/my_home_furniture_view.dart';
import '../../widgets/my_home/my_home_grid.dart';
import '../../widgets/my_home/my_home_grid_painter.dart';
import '../../widgets/my_home/my_home_names.dart';
import '../../widgets/my_home/my_home_room_geometry.dart';
import '../../widgets/my_home/my_home_room_painter.dart';
import '../../widgets/my_home/my_home_top_bar.dart';
import '../../widgets/my_home/my_home_wardrobe_overlay.dart';
import '../../widgets/my_home/my_home_weapon_shop_overlay.dart';
import '../../widgets/my_home/my_home_zoom_controls.dart';

/// Full-screen My Home diorama with draggable furniture and a shop drawer.
class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});
  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {
  bool _drawerOpen = false;
  bool _wardrobeDoorOpen = false;
  bool _wardrobeOverlayOpen = false;
  bool _weaponShopOpen = false;
  Timer? _wardrobeDrawerTimer;
  MyHomeDrawerTab _tab = MyHomeDrawerTab.furniture;
  late final MyHomeCharacterController _character;
  List<MyHomeFurniture> _placed = const [];
  final GlobalKey _worldKey = GlobalKey();
  final GlobalKey<MyHomeCameraState> _cameraKey = GlobalKey();
  MyHomeFurnitureDragState? _furnitureDrag;
  // Mouse press on an actor; panning with it would cancel the long press.
  int? _actorMousePointer;
  @override
  void initState() {
    super.initState();
    _character = MyHomeCharacterController(placedFurniture: () => _placed);
  }

  @override
  void dispose() {
    _wardrobeDrawerTimer?.cancel();
    _character.dispose();
    super.dispose();
  }

  void _openDrawer(MyHomeDrawerTab tab) {
    setState(() {
      _drawerOpen = true;
      _wardrobeDoorOpen = true;
      _tab = tab;
    });
    _character.setDrawerOpen(true);
  }

  void _openWardrobe() {
    if (_drawerOpen || _wardrobeOverlayOpen) return;
    if (_wardrobeDrawerTimer != null) return;
    setState(() => _wardrobeDoorOpen = true);
    _character.setDrawerOpen(true);
    _wardrobeDrawerTimer = Timer(AppDurations.myHomeWardrobeDrawerDelay, () {
      _wardrobeDrawerTimer = null;
      if (!mounted) return;
      setState(() => _wardrobeOverlayOpen = true);
    });
  }

  void _openWeaponShop() {
    if (!_canPanRoom() || _furnitureDrag?.dragging == true) return;
    setState(() => _weaponShopOpen = true);
    _character.setDrawerOpen(true);
  }

  void _closeDrawer() {
    _wardrobeDrawerTimer?.cancel();
    _wardrobeDrawerTimer = null;
    if (!_drawerOpen &&
        !_wardrobeDoorOpen &&
        !_wardrobeOverlayOpen &&
        !_weaponShopOpen) {
      return;
    }
    setState(() {
      _drawerOpen = false;
      _wardrobeDoorOpen = false;
      _wardrobeOverlayOpen = false;
      _weaponShopOpen = false;
    });
    _character.setDrawerOpen(false);
  }

  bool _canPanRoom() {
    final drag = _furnitureDrag?.dragging == true || _character.isCarried;
    final overlayOpen =
        _drawerOpen ||
        _wardrobeDoorOpen ||
        _wardrobeOverlayOpen ||
        _weaponShopOpen;
    return !drag && !overlayOpen;
  }

  void _onFloorTap(Offset position, MyHomeRoomGeometry room) {
    if (_drawerOpen) return;
    if (position.dy <= room.floorBoundaryY(position.dx)) return;
    if (position.dy >= room.frontWallTopY) return;
    final coords = room.floorCoords(position);
    _character.moveToUserTarget(coords.u, coords.v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    _placed = state.placedFurniture;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final world = MyHomeRoomGeometry.worldSizeFor(viewport);
        final room = MyHomeRoomGeometry(world, viewportSize: viewport);
        final actorWidth = room.actorWidth;
        final actorHeight = room.actorHeight;
        ({double u, double v}) dragCoords(Offset globalPosition) {
          final box =
              _worldKey.currentContext?.findRenderObject() as RenderBox?;
          final local = box?.globalToLocal(globalPosition) ?? globalPosition;
          return room.floorCoords(local);
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            ListenableBuilder(
              listenable: _character,
              builder: (context, _) {
                final characterFoot = room.floorPoint(
                  _character.u,
                  _character.v,
                );
                final drag = _furnitureDrag;
                final actors = <({double footY, Widget child})>[
                  for (final item in state.placedFurniture)
                    (
                      footY: drag != null && drag.dragging && drag.id == item.id
                          ? double.infinity
                          : room.floorPoint(item.u, item.v).dy,
                      child: MyHomeFurnitureView(
                        key: ValueKey(item.id),
                        furniture: item,
                        label: myHomeFurnitureName(l10n, item.id),
                        room: room,
                        onMoved: state.moveFurniture,
                        dragCoords: dragCoords,
                        placedFurniture: state.placedFurniture,
                        onDragStateChanged: (value) =>
                            setState(() => _furnitureDrag = value),
                        onTap: switch (item.id) {
                          MyHomeFurniture.wardrobeId => _openWardrobe,
                          MyHomeFurniture.weaponRackId => _openWeaponShop,
                          _ => null,
                        },
                        wardrobeOpen: _wardrobeDoorOpen,
                      ),
                    ),
                  (
                    footY: _character.isCarried
                        ? double.infinity
                        : characterFoot.dy,
                    child: Positioned(
                      key: const ValueKey('my_home_character'),
                      left: characterFoot.dx - actorWidth / 2,
                      top: characterFoot.dy - actorHeight,
                      width: actorWidth,
                      height: actorHeight,
                      child: MyHomeCharacterActor(
                        controller: _character,
                        room: room,
                        dragCoords: dragCoords,
                      ),
                    ),
                  ),
                ]..sort((a, b) => a.footY.compareTo(b.footY));
                final camera = MyHomeCamera(
                  key: _cameraKey,
                  followCharacter: !_character.isAutoMode,
                  viewportSize: viewport,
                  worldSize: world,
                  characterU: _character.u,
                  characterV: _character.v,
                  child: Stack(
                    key: _worldKey,
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      MyHomeDioramaFrame(themeId: state.myHomeThemeId),
                      MyHomeRoomBackground(
                        themeId: state.myHomeThemeId,
                        viewportSize: viewport,
                      ),
                      MyHomeGridOverlay(room: room, drag: _furnitureDrag),
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (details) =>
                              _onFloorTap(details.localPosition, room),
                        ),
                      ),
                      Listener(
                        onPointerDown: (event) {
                          if (event.kind == PointerDeviceKind.mouse) {
                            _actorMousePointer = event.pointer;
                          }
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [for (final actor in actors) actor.child],
                        ),
                      ),
                    ],
                  ),
                );
                return ColoredBox(
                  color: MyHomeThemeColors.of(state.myHomeThemeId).backdrop,
                  child: MyHomeCameraGestures(
                    cameraKey: _cameraKey,
                    canMove: _canPanRoom,
                    allowPointer: (event) =>
                        event.pointer != _actorMousePointer,
                    onMove: _character.enterAutoMode,
                    child: camera,
                  ),
                );
              },
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MyHomeTopBar(
                onDecorate: () => _openDrawer(MyHomeDrawerTab.furniture),
              ),
            ),
            MyHomeAutoBadge(character: _character),
            Positioned(
              right: AppSpacing.md,
              bottom:
                  viewport.height *
                      (1 - MyHomeRoomGeometry.bottomBarTopFactor) +
                  AppSpacing.md,
              child: MyHomeZoomControls(
                cameraKey: _cameraKey,
                canZoom: _canPanRoom,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_drawerOpen,
                child: AnimatedOpacity(
                  opacity: _drawerOpen ? 1 : 0,
                  duration: AppDurations.myHomeDrawerDuration,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeDrawer,
                    child: const ColoredBox(color: AppColors.myHomeScrim),
                  ),
                ),
              ),
            ),
            MyHomeDrawer(
              open: _drawerOpen,
              tab: _tab,
              onTabChanged: (tab) => setState(() => _tab = tab),
              onClose: _closeDrawer,
            ),
            WardrobeOverlay(open: _wardrobeOverlayOpen, onClose: _closeDrawer),
            WeaponShopOverlay(open: _weaponShopOpen, onClose: _closeDrawer),
          ],
        );
      },
    );
  }
}
