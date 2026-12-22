import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/my_home/my_home_drawer.dart';
import '../../widgets/my_home/my_home_furniture_view.dart';
import '../../widgets/my_home/my_home_names.dart';
import '../../widgets/my_home/my_home_room_geometry.dart';
import '../../widgets/my_home/my_home_room_painter.dart';
import '../../widgets/my_home/my_home_top_bar.dart';
import '../../widgets/shop/shop_character_slot.dart';

/// Full-screen My Home diorama with draggable furniture and a shop drawer.
class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {
  bool _drawerOpen = false;
  MyHomeDrawerTab _tab = MyHomeDrawerTab.furniture;

  void _openDrawer(MyHomeDrawerTab tab) {
    setState(() {
      _drawerOpen = true;
      _tab = tab;
    });
  }

  void _closeDrawer() {
    if (!_drawerOpen) return;
    setState(() => _drawerOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final room = MyHomeRoomGeometry(size);
        final actorWidth = size.width * AppSpacing.myHomeActorWidthFactor;
        final actorHeight = size.height * AppSpacing.myHomeActorHeightFactor;
        final characterFoot = room.floorPoint(
          AppSpacing.myHomeCharacterU,
          AppSpacing.myHomeCharacterV,
        );

        final actors = <({double footY, Widget child})>[
          for (final item in state.placedFurniture)
            (
              footY: room.floorPoint(item.u, item.v).dy,
              child: MyHomeFurnitureView(
                key: ValueKey(item.id),
                furniture: item,
                label: myHomeFurnitureName(l10n, item.id),
                room: room,
                onMoved: state.moveFurniture,
              ),
            ),
          (
            footY: characterFoot.dy,
            child: Positioned(
              left: characterFoot.dx - actorWidth / 2,
              top: characterFoot.dy - actorHeight,
              width: actorWidth,
              height: actorHeight,
              child: const IgnorePointer(child: ShopCharacterSlot()),
            ),
          ),
        ]..sort((a, b) => a.footY.compareTo(b.footY));

        final wardrobe = room.wardrobeRect;

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: MyHomeRoomPainter(
                colors: MyHomeThemeColors.of(state.myHomeThemeId),
                wardrobeOpen: _drawerOpen,
              ),
            ),
            Positioned.fromRect(
              rect: wardrobe,
              child: Semantics(
                button: true,
                label: l10n.myHomeWardrobe,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openDrawer(MyHomeDrawerTab.wardrobe),
                ),
              ),
            ),
            for (final actor in actors) actor.child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MyHomeTopBar(
                onDecorate: () => _openDrawer(MyHomeDrawerTab.furniture),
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
          ],
        );
      },
    );
  }
}
