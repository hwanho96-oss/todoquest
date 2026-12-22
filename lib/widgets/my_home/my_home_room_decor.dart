import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';
import 'my_home_room_geometry.dart';

/// Pixel wardrobe and corner lamp standing on the My Home floor.
class MyHomeRoomDecor extends StatelessWidget {
  const MyHomeRoomDecor({
    super.key,
    required this.room,
    required this.wardrobeOpen,
    required this.onWardrobeTap,
  });

  final MyHomeRoomGeometry room;
  final bool wardrobeOpen;
  final VoidCallback onWardrobeTap;

  double get _scale => room.viewportSize.width / AppSpacing.designWidth;

  Positioned _sprite({
    required String path,
    required String label,
    required double sourceWidth,
    required double sourceHeight,
    required int pixelScale,
    required double centerX,
    required double bottom,
  }) {
    final scale = pixelScale * _scale;
    final width = sourceWidth * scale;
    final height = sourceHeight * scale;
    return Positioned(
      left: centerX - width / 2,
      top: bottom - height,
      width: width,
      height: height,
      child: IgnorePointer(
        child: SafeAssetImage(
          assetPath: path,
          label: label,
          width: width,
          height: height,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = room.size;
    final wardrobeX = size.width * AppSpacing.myHomeWardrobeFloorXFactor;
    final wardrobeBottom =
        room.floorBoundaryY(wardrobeX) +
        size.height * AppSpacing.myHomeWardrobeFloorDropFactor;
    final lampX = size.width * AppSpacing.myHomeLampFloorXFactor;
    final lampBottom =
        room.floorBoundaryY(lampX) +
        size.height * AppSpacing.myHomeLampFloorDropFactor;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _sprite(
          path: ArtAssets.myHomeLampCorner,
          label: 'lamp',
          sourceWidth: 64,
          sourceHeight: 96,
          pixelScale: AppSpacing.myHomeLampPixelScale,
          centerX: lampX,
          bottom: lampBottom,
        ),
        _tappable(
          _sprite(
            path: wardrobeOpen
                ? ArtAssets.myHomeWardrobeOpen
                : ArtAssets.myHomeWardrobeClosed,
            label: l10n.myHomeWardrobe,
            sourceWidth: 96,
            sourceHeight: 96,
            pixelScale: AppSpacing.myHomeWardrobePixelScale,
            centerX: wardrobeX,
            bottom: wardrobeBottom,
          ),
          label: l10n.myHomeWardrobe,
        ),
      ],
    );
  }

  Widget _tappable(Positioned sprite, {required String label}) {
    return Positioned(
      left: sprite.left,
      top: sprite.top,
      width: sprite.width,
      height: sprite.height,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onWardrobeTap,
          child: IgnorePointer(child: sprite.child),
        ),
      ),
    );
  }
}
