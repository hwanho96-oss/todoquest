import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_furniture_painter.dart';
import 'my_home_furniture_sprite.dart';
import 'my_home_grid.dart';
import 'my_home_room_geometry.dart';

/// Furniture that moves onto the 8×8 grid after a long press.
class MyHomeFurnitureView extends StatefulWidget {
  const MyHomeFurnitureView({
    super.key,
    required this.furniture,
    required this.label,
    required this.room,
    required this.onMoved,
    required this.dragCoords,
    required this.placedFurniture,
    required this.onDragStateChanged,
    this.onTap,
    this.wardrobeOpen = false,
  });

  /// Called on a short tap. The wardrobe uses this to open its drawer.
  final VoidCallback? onTap;

  /// Whether the wardrobe doors should animate open.
  final bool wardrobeOpen;

  final MyHomeFurniture furniture;
  final String label;
  final MyHomeRoomGeometry room;
  final void Function(String id, double u, double v) onMoved;

  /// Converts a global pointer position into world floor coordinates.
  final ({double u, double v}) Function(Offset globalPosition) dragCoords;
  final List<MyHomeFurniture> placedFurniture;
  final ValueChanged<MyHomeFurnitureDragState> onDragStateChanged;

  @override
  State<MyHomeFurnitureView> createState() => _MyHomeFurnitureViewState();
}

class _MyHomeFurnitureViewState extends State<MyHomeFurnitureView> {
  bool _dragging = false;
  double? _u;
  double? _v;
  Offset _grabOffset = Offset.zero;

  MyHomeGrid get _grid => MyHomeGrid(widget.room);

  Offset _pointOf(double u, double v) => widget.room.floorPoint(u, v);

  Offset _pointerPoint(Offset globalPosition) {
    final coords = widget.dragCoords(globalPosition);
    return _pointOf(coords.u, coords.v);
  }

  double _startU = 0;
  double _startV = 0;
  double _validU = 0;
  double _validV = 0;
  MyHomeGridCell _cell = const MyHomeGridCell(0, 0);
  bool _overlapping = false;

  double get u => _u ?? widget.furniture.u;
  double get v => _v ?? widget.furniture.v;

  @override
  void didUpdateWidget(MyHomeFurnitureView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging &&
        (oldWidget.furniture.u != widget.furniture.u ||
            oldWidget.furniture.v != widget.furniture.v)) {
      _u = null;
      _v = null;
    }
  }

  bool _occupied(MyHomeGridCell cell) => _grid.isOccupied(
    cell,
    movingId: widget.furniture.id,
    placed: widget.placedFurniture,
  );

  void _report(bool dragging) {
    widget.onDragStateChanged(
      MyHomeFurnitureDragState(
        id: widget.furniture.id,
        dragging: dragging,
        cell: _cell,
        overlapping: _overlapping,
      ),
    );
  }

  void _placeOn(MyHomeGridCell cell) {
    final center = _grid.cellCenter(cell.col, cell.row);
    _cell = cell;
    _overlapping = _occupied(cell);
    _u = center.u;
    _v = center.v;
    if (!_overlapping) {
      _validU = center.u;
      _validV = center.v;
    }
  }

  void _start(LongPressStartDetails details) {
    HapticFeedback.mediumImpact();
    final pointer = _pointerPoint(details.globalPosition);
    _startU = widget.furniture.u;
    _startV = widget.furniture.v;
    _grabOffset = _pointOf(_startU, _startV) - pointer;
    _validU = _startU;
    _validV = _startV;
    setState(() {
      _dragging = true;
      _placeOn(_grid.snapToCell(_startU, _startV));
      if (_overlapping) {
        _u = _startU;
        _v = _startV;
      }
    });
    _report(true);
  }

  void _move(LongPressMoveUpdateDetails details) {
    if (!_dragging) return;
    final pointer = _pointerPoint(details.globalPosition);
    setState(() {
      _placeOn(_grid.snapPoint(pointer + _grabOffset));
    });
    _report(true);
  }

  void _finish({required bool save}) {
    if (!_dragging) return;
    final nextU = _overlapping ? _validU : u;
    final nextV = _overlapping ? _validV : v;
    setState(() {
      _dragging = false;
      _overlapping = false;
      _u = save ? nextU : _startU;
      _v = save ? nextV : _startV;
    });
    _report(false);
    if (save) widget.onMoved(widget.furniture.id, nextU, nextV);
  }

  @override
  Widget build(BuildContext context) {
    final sprite = MyHomeFurnitureSprite.supports(widget.furniture.id);
    final scale = widget.room.viewportSize.width / AppSpacing.designWidth;
    var width = widget.room.actorWidth;
    var height = widget.room.actorHeight;
    if (widget.furniture.id == MyHomeFurniture.wardrobeId ||
        widget.furniture.id == MyHomeFurniture.weaponRackId) {
      width =
          AppSpacing.myHomeWardrobeSourceWidth *
          AppSpacing.myHomeWardrobePixelScale *
          scale;
      height =
          AppSpacing.myHomeWardrobeSourceHeight *
          AppSpacing.myHomeWardrobePixelScale *
          scale;
    } else if (widget.furniture.id == MyHomeFurniture.lampId) {
      width =
          AppSpacing.myHomeLampSourceWidth *
          AppSpacing.myHomeLampPixelScale *
          scale;
      height =
          AppSpacing.myHomeLampSourceHeight *
          AppSpacing.myHomeLampPixelScale *
          scale;
    }
    var foot = widget.room.floorPoint(u, v);
    if (sprite) {
      // Stand on the front corner of the cell so the sprite settles inside
      // the highlighted tile and its back rests against the baseboard.
      final cell = _dragging ? _cell : _grid.snapToCell(u, v);
      foot = _grid.pointAt(cell.col + 1.0, cell.row + 1.0);
    }

    return Positioned(
      left: foot.dx - width / 2,
      top: foot.dy - height,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap ?? () {},
        onLongPressStart: _start,
        onLongPressMoveUpdate: _move,
        onLongPressEnd: (_) => _finish(save: true),
        onLongPressCancel: () => _finish(save: false),
        child: Transform.translate(
          offset: Offset(0, _dragging ? -AppSpacing.myHomeFurnitureLift : 0),
          child: Transform.scale(
            scale: _dragging ? AppSpacing.myHomeFurnitureLiftScale : 1,
            alignment: Alignment.bottomCenter,
            child: sprite ? _sprite() : _body(),
          ),
        ),
      ),
    );
  }

  Widget _sprite() {
    final image = MyHomeFurnitureSprite(
      id: widget.furniture.id,
      label: widget.label,
      viewportWidth: widget.room.viewportSize.width,
      wardrobeOpen: widget.wardrobeOpen,
      dragging: _dragging,
      overlapping: _overlapping,
    );
    if (widget.furniture.id != MyHomeFurniture.wardrobeId) return image;
    return Semantics(button: true, label: widget.label, child: image);
  }

  Widget _body() {
    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            painter: MyHomeFurniturePainter(
              id: widget.furniture.id,
              dragging: _dragging,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.myHomeOverlayButton,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: _dragging
                ? Border.all(
                    color: _overlapping
                        ? AppColors.myHomeGridBlockedBorder
                        : AppColors.myHomeDragHighlight,
                    width: AppSpacing.myHomeDragBorderWidth,
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(color: AppColors.inkPixel),
            ),
          ),
        ),
      ],
    );
  }
}
