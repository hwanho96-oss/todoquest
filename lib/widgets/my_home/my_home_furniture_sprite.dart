import 'package:flutter/material.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';

/// Pixel image of the movable wardrobe or corner lamp.
class MyHomeFurnitureSprite extends StatelessWidget {
  const MyHomeFurnitureSprite({
    super.key,
    required this.id,
    required this.label,
    required this.viewportWidth,
    this.wardrobeOpen = false,
    this.dragging = false,
    this.overlapping = false,
    this.thumbnail = false,
  });

  final String id;
  final String label;
  final double viewportWidth;
  final bool wardrobeOpen;
  final bool dragging;
  final bool overlapping;

  /// Fits the sprite inside a drawer card instead of using the room scale.
  final bool thumbnail;

  static bool supports(String id) =>
      id == MyHomeFurniture.wardrobeId ||
      id == MyHomeFurniture.lampId ||
      id == MyHomeFurniture.weaponRackId;

  @override
  Widget build(BuildContext context) {
    final scale = viewportWidth / AppSpacing.designWidth;
    final lamp = id == MyHomeFurniture.lampId;
    final pixelScale = lamp
        ? AppSpacing.myHomeLampPixelScale
        : AppSpacing.myHomeWardrobePixelScale;
    final sourceWidth = lamp
        ? AppSpacing.myHomeLampSourceWidth
        : AppSpacing.myHomeWardrobeSourceWidth;
    final sourceHeight = lamp
        ? AppSpacing.myHomeLampSourceHeight
        : AppSpacing.myHomeWardrobeSourceHeight;

    final Widget image;
    if (thumbnail) {
      image = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: sourceWidth,
          height: sourceHeight,
          child: id == MyHomeFurniture.weaponRackId
              ? const _WeaponRackPlaceholder()
              : SafeAssetImage(
                  assetPath: lamp
                      ? ArtAssets.myHomeLampCorner
                      : ArtAssets.myHomeWardrobeClosed,
                  label: label,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
        ),
      );
    } else {
      final width = sourceWidth * pixelScale * scale;
      final height = sourceHeight * pixelScale * scale;
      image = Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: width,
          height: height,
          child: id == MyHomeFurniture.weaponRackId
              ? const _WeaponRackPlaceholder()
              : lamp
              ? SafeAssetImage(
                  assetPath: ArtAssets.myHomeLampCorner,
                  label: label,
                  width: width,
                  height: height,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                )
              : MyHomeWardrobeAnimation(
                  open: wardrobeOpen,
                  label: label,
                  width: width,
                  height: height,
                ),
        ),
      );
    }

    if (!dragging) return image;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: overlapping
              ? AppColors.myHomeGridBlockedBorder
              : AppColors.myHomeDragHighlight,
          width: AppSpacing.myHomeDragBorderWidth,
        ),
      ),
      child: image,
    );
  }
}

/// Temporary stand-in until the weapon rack pixel image is in assets/.
class _WeaponRackPlaceholder extends StatelessWidget {
  const _WeaponRackPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomCenter,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Icon(Icons.shelves, color: AppColors.myHomeWardrobeDark),
      ),
    );
  }
}

/// Plays wardrobe sheet frames f0 to f8 while opening, and back while closing.
class MyHomeWardrobeAnimation extends StatefulWidget {
  const MyHomeWardrobeAnimation({
    super.key,
    required this.open,
    required this.label,
    required this.width,
    required this.height,
  });

  final bool open;
  final String label;
  final double width;
  final double height;

  @override
  State<MyHomeWardrobeAnimation> createState() =>
      _MyHomeWardrobeAnimationState();
}

class _MyHomeWardrobeAnimationState extends State<MyHomeWardrobeAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.myHomeWardrobeDoor,
      value: widget.open ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(MyHomeWardrobeAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    if (widget.open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const sheetFrames = AppSpacing.myHomeWardrobeSheetFrames;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final frame = (_controller.value * AppSpacing.myHomeWardrobeLastFrame)
            .round()
            .clamp(0, AppSpacing.myHomeWardrobeLastFrame);
        final alignmentX = -1 + 2 * frame / (sheetFrames - 1);
        return ClipRect(
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: OverflowBox(
              alignment: Alignment(alignmentX, 0),
              minWidth: widget.width * sheetFrames,
              maxWidth: widget.width * sheetFrames,
              minHeight: widget.height,
              maxHeight: widget.height,
              child: SafeAssetImage(
                assetPath: ArtAssets.myHomeWardrobeSheet,
                label: widget.label,
                width: widget.width * sheetFrames,
                height: widget.height,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
          ),
        );
      },
    );
  }
}
