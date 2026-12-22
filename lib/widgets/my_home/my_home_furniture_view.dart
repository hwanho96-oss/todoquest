import 'package:flutter/material.dart';

import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_furniture_painter.dart';
import 'my_home_room_geometry.dart';

/// Draggable furniture standing with its feet on the isometric floor.
class MyHomeFurnitureView extends StatefulWidget {
  const MyHomeFurnitureView({
    super.key,
    required this.furniture,
    required this.label,
    required this.room,
    required this.onMoved,
  });

  final MyHomeFurniture furniture;
  final String label;
  final MyHomeRoomGeometry room;
  final void Function(String id, double u, double v) onMoved;

  @override
  State<MyHomeFurnitureView> createState() => _MyHomeFurnitureViewState();
}

class _MyHomeFurnitureViewState extends State<MyHomeFurnitureView> {
  bool _dragging = false;
  double? _u;
  double? _v;
  Offset _dragFoot = Offset.zero;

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

  void _moveBy(Offset delta) {
    _dragFoot += delta;
    final coords = widget.room.floorCoords(_dragFoot);
    setState(() {
      _u = coords.u;
      _v = coords.v;
    });
  }

  void _finish() {
    if (!_dragging) return;
    final nextU = u;
    final nextV = v;
    setState(() => _dragging = false);
    widget.onMoved(widget.furniture.id, nextU, nextV);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.room.size;
    final width = size.width * AppSpacing.myHomeActorWidthFactor;
    final height = size.height * AppSpacing.myHomeActorHeightFactor;
    final foot = widget.room.floorPoint(u, v);

    return Positioned(
      left: foot.dx - width / 2,
      top: foot.dy - height,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        onPanStart: (details) {
          _dragFoot = foot;
          setState(() {
            _dragging = true;
            _u = widget.furniture.u;
            _v = widget.furniture.v;
          });
        },
        onPanUpdate: (details) => _moveBy(details.delta),
        onPanEnd: (_) => _finish(),
        onPanCancel: _finish,
        child: Column(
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
                        color: AppColors.myHomeDragHighlight,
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
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkPixel,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
