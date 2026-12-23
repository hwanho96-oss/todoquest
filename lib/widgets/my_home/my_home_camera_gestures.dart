import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import 'my_home_camera.dart';

/// Pans and zooms the My Home camera by drag, pinch, and mouse wheel.
///
/// This wraps the camera from the outside, so gesture positions are viewport
/// coordinates and the empty space around the diorama also responds.
class MyHomeCameraGestures extends StatefulWidget {
  const MyHomeCameraGestures({
    super.key,
    required this.cameraKey,
    required this.canMove,
    required this.allowPointer,
    required this.onMove,
    required this.child,
  });

  final GlobalKey<MyHomeCameraState> cameraKey;

  /// Checked on every event; false while dragging or while an overlay is open.
  final bool Function() canMove;

  /// Whether a pressed pointer may pan or pinch the room.
  final bool Function(PointerDownEvent event) allowPointer;

  /// Called when a drag or pinch moves the camera.
  final VoidCallback onMove;
  final Widget child;

  @override
  State<MyHomeCameraGestures> createState() => _MyHomeCameraGesturesState();
}

class _MyHomeCameraGesturesState extends State<MyHomeCameraGestures> {
  double _lastScale = 1;

  void _onScaleStart(ScaleStartDetails details) {
    _lastScale = 1;
    if (widget.canMove()) widget.onMove();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final factor = _lastScale > 0 ? details.scale / _lastScale : 1.0;
    _lastScale = details.scale;
    if (!widget.canMove()) return;
    widget.onMove();
    final camera = widget.cameraKey.currentState;
    camera?.panBy(details.focalPointDelta);
    if (factor > 0 && factor != 1) {
      camera?.zoomBy(factor, details.localFocalPoint);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (!widget.canMove()) return;
    final factor = switch (event) {
      PointerScrollEvent() => math.exp(
        -event.scrollDelta.dy * AppSpacing.myHomeZoomWheelRate,
      ),
      // Trackpad pinch on the web.
      PointerScaleEvent() => event.scale,
      _ => 1.0,
    };
    if (factor == 1) return;
    widget.cameraKey.currentState?.zoomBy(factor, event.localPosition);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          _RoomScaleRecognizer:
              GestureRecognizerFactoryWithHandlers<_RoomScaleRecognizer>(
                () => _RoomScaleRecognizer(debugOwner: this),
                (recognizer) => recognizer
                  ..allowPointer = widget.allowPointer
                  ..dragStartBehavior = DragStartBehavior.start
                  ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                  ..onStart = _onScaleStart
                  ..onUpdate = _onScaleUpdate,
              ),
        },
        child: widget.child,
      ),
    );
  }
}

class _RoomScaleRecognizer extends ScaleGestureRecognizer {
  _RoomScaleRecognizer({super.debugOwner});

  bool Function(PointerDownEvent event)? allowPointer;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    return (allowPointer?.call(event) ?? true) && super.isPointerAllowed(event);
  }
}
