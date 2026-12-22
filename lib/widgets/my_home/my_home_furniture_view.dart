import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_furniture_painter.dart';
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
  });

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
  double _offsetU = 0;
  double _offsetV = 0;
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

  bool _occupied(MyHomeGridCell cell) => MyHomeGrid.isOccupied(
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
    final center = MyHomeGrid.cellCenter(cell.col, cell.row);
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
    final pointer = widget.dragCoords(details.globalPosition);
    _startU = widget.furniture.u;
    _startV = widget.furniture.v;
    _offsetU = _startU - pointer.u;
    _offsetV = _startV - pointer.v;
    _validU = _startU;
    _validV = _startV;
    setState(() {
      _dragging = true;
      _placeOn(MyHomeGrid.snapToCell(_startU, _startV));
      if (_overlapping) {
        _u = _startU;
        _v = _startV;
      }
    });
    _report(true);
  }

  void _move(LongPressMoveUpdateDetails details) {
    if (!_dragging) return;
    final pointer = widget.dragCoords(details.globalPosition);
    setState(() {
      _placeOn(
        MyHomeGrid.snapToCell(pointer.u + _offsetU, pointer.v + _offsetV),
      );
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
    final width = widget.room.actorWidth;
    final height = widget.room.actorHeight;
    final foot = widget.room.floorPoint(u, v);

    return Positioned(
      left: foot.dx - width / 2,
      top: foot.dy - height,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onLongPressStart: _start,
        onLongPressMoveUpdate: _move,
        onLongPressEnd: (_) => _finish(save: true),
        onLongPressCancel: () => _finish(save: false),
        child: Transform.translate(
          offset: Offset(0, _dragging ? -AppSpacing.myHomeFurnitureLift : 0),
          child: Transform.scale(
            scale: _dragging ? AppSpacing.myHomeFurnitureLiftScale : 1,
            alignment: Alignment.bottomCenter,
            child: _body(),
          ),
        ),
      ),
    );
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
