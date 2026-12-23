import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import 'my_home_room_geometry.dart';

/// Camera math for the My Home room world.
///
/// Offsets are in viewport pixels: `screen = world * zoom - offset`.
class MyHomeCameraFollow {
  const MyHomeCameraFollow._();

  /// Zoom at which the whole [world] floats inside [viewport] with a margin.
  static double minZoomFor(Size world, Size viewport) {
    if (world.isEmpty || viewport.isEmpty) return AppSpacing.myHomeDefaultZoom;
    final fit = math.min(
      viewport.width / world.width,
      viewport.height / world.height,
    );
    return math.min(
      AppSpacing.myHomeDefaultZoom,
      fit * AppSpacing.myHomeDioramaFitFactor,
    );
  }

  /// Keeps [zoom] between the diorama zoom and the maximum zoom.
  static double clampZoom(double zoom, Size world, Size viewport) {
    return zoom
        .clamp(minZoomFor(world, viewport), AppSpacing.myHomeMaxZoom)
        .toDouble();
  }

  /// Keeps [offset] inside the zoomed world, and centers any axis on which the
  /// zoomed world is smaller than the viewport.
  static Offset clampOffset(
    Offset offset,
    Size world,
    Size viewport, {
    double zoom = AppSpacing.myHomeDefaultZoom,
  }) {
    double axis(double value, double worldLength, double viewportLength) {
      final extra = worldLength * zoom - viewportLength;
      return extra < 0 ? extra / 2 : value.clamp(0.0, extra).toDouble();
    }

    return Offset(
      axis(offset.dx, world.width, viewport.width),
      axis(offset.dy, world.height, viewport.height),
    );
  }

  /// Offset after zooming so the world point under [focalPoint] stays there.
  static Offset zoomedOffset(
    Offset offset,
    Offset focalPoint, {
    required double from,
    required double to,
  }) {
    return (offset + focalPoint) * (to / from) - focalPoint;
  }

  /// Maps a normalized floor coordinate onto `0..maxOffset`.
  ///
  /// Values at or below [AppSpacing.myHomeCameraCoordStart] map to 0, and
  /// values at or above [AppSpacing.myHomeCameraCoordEnd] map to [maxOffset].
  static double offsetForCoord(double coord, double maxOffset) {
    const start = AppSpacing.myHomeCameraCoordStart;
    const end = AppSpacing.myHomeCameraCoordEnd;
    if (coord <= start) return 0;
    if (coord >= end) return maxOffset;
    final t = (coord - start) / (end - start);
    return maxOffset * t;
  }

  /// Target offset from the character's normalized floor coordinates [u], [v].
  ///
  /// Other zooms scale the default framing around the character's feet, so the
  /// character never slides under the bottom bar when zoomed in.
  static Offset targetFor({
    required double u,
    required double v,
    required Size world,
    required Size viewport,
    double zoom = AppSpacing.myHomeDefaultZoom,
  }) {
    final maxX = math.max(0.0, world.width - viewport.width);
    final maxY = math.max(0.0, world.height - viewport.height);
    final base = Offset(offsetForCoord(u, maxX), offsetForCoord(v, maxY));
    final foot = MyHomeRoomGeometry(
      world,
      viewportSize: viewport,
    ).floorPoint(u, v);
    final target = zoomedOffset(
      base,
      foot - base,
      from: AppSpacing.myHomeDefaultZoom,
      to: zoom,
    );
    return clampOffset(target, world, viewport, zoom: zoom);
  }

  static double _easeAlpha(Duration elapsed) {
    final tau = AppDurations.myHomeCameraFollowTime.inMicroseconds;
    if (tau <= 0 || elapsed <= Duration.zero) return 0;
    return 1 - math.exp(-elapsed.inMicroseconds / tau);
  }

  /// Eases [current] toward [target] over [elapsed].
  static Offset smooth(Offset current, Offset target, Duration elapsed) {
    final next = Offset.lerp(current, target, _easeAlpha(elapsed))!;
    return (next - target).distance < 0.05 ? target : next;
  }

  /// Eases the [current] zoom toward [target] over [elapsed].
  static double smoothZoom(double current, double target, Duration elapsed) {
    final next = current + (target - current) * _easeAlpha(elapsed);
    return (next - target).abs() < 0.001 ? target : next;
  }
}

/// Shows the room world through a viewport and follows the character.
class MyHomeCamera extends StatefulWidget {
  const MyHomeCamera({
    super.key,
    required this.viewportSize,
    required this.worldSize,
    required this.characterU,
    required this.characterV,
    required this.child,
    this.followCharacter = true,
  });

  final Size viewportSize;
  final Size worldSize;
  final double characterU;
  final double characterV;
  final Widget child;

  /// When false, the camera stays where it is until [MyHomeCameraState.panBy].
  final bool followCharacter;

  @override
  State<MyHomeCamera> createState() => MyHomeCameraState();
}

/// State of [MyHomeCamera], including zoom and manual panning.
class MyHomeCameraState extends State<MyHomeCamera>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late Offset _offset;
  double _zoom = AppSpacing.myHomeDefaultZoom;
  double? _zoomTarget;
  Duration _lastTick = Duration.zero;
  bool _manualPan = false;

  @override
  void initState() {
    super.initState();
    _offset = _followOffset(_zoom);
    _ticker = createTicker(_onTick)..start();
  }

  Offset _followOffset(double zoom) => MyHomeCameraFollow.targetFor(
    u: widget.characterU,
    v: widget.characterV,
    world: widget.worldSize,
    viewport: widget.viewportSize,
    zoom: zoom,
  );

  Offset _clamp(Offset offset, double zoom) => MyHomeCameraFollow.clampOffset(
    offset,
    widget.worldSize,
    widget.viewportSize,
    zoom: zoom,
  );

  /// Current camera offset in viewport pixels.
  Offset get offset => _offset;

  /// Current zoom, where 1 is the default view.
  double get zoom => _zoom;

  /// Zoom the camera is easing toward, or [zoom] when it is settled.
  double get targetZoom => _zoomTarget ?? _zoom;

  /// Smallest zoom, where the whole room is visible as a diorama.
  double get minZoom =>
      MyHomeCameraFollow.minZoomFor(widget.worldSize, widget.viewportSize);

  /// Moves the room with the finger by [delta] viewport pixels and stops
  /// following the character until follow is switched on again.
  void panBy(Offset delta) {
    _manualPan = true;
    _zoomTarget = null;
    final next = _clamp(_offset - delta, _zoom);
    if (next == _offset) return;
    setState(() => _offset = next);
  }

  /// Multiplies the zoom by [scaleFactor], keeping the room point under
  /// [focalPoint] (viewport coordinates) in place.
  void zoomBy(double scaleFactor, Offset focalPoint) {
    _zoomTarget = null;
    _applyZoom(_zoom * scaleFactor, focalPoint);
  }

  /// Zooms to [targetZoom] around the viewport center, easing if [animate].
  void setZoom(double targetZoom, {bool animate = false}) {
    if (animate) {
      _zoomTarget = _clampZoom(targetZoom);
      return;
    }
    _zoomTarget = null;
    _applyZoom(targetZoom, widget.viewportSize.center(Offset.zero));
  }

  double _clampZoom(double zoom) =>
      MyHomeCameraFollow.clampZoom(zoom, widget.worldSize, widget.viewportSize);

  void _applyZoom(double zoom, Offset focalPoint) {
    final next = _clampZoom(zoom);
    if (next == _zoom) return;
    final offset = MyHomeCameraFollow.zoomedOffset(
      _offset,
      focalPoint,
      from: _zoom,
      to: next,
    );
    setState(() {
      _zoom = next;
      _offset = _clamp(offset, next);
    });
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    final goal = _zoomTarget;
    if (goal != null) {
      final next = MyHomeCameraFollow.smoothZoom(_zoom, goal, dt);
      if (next == goal) _zoomTarget = null;
      _applyZoom(next, widget.viewportSize.center(Offset.zero));
    }
    var offset = _offset;
    if (widget.followCharacter && !_manualPan) {
      offset = MyHomeCameraFollow.smooth(offset, _followOffset(_zoom), dt);
    }
    offset = _clamp(offset, _zoom);
    if ((offset - _offset).distance > 0.01) setState(() => _offset = offset);
  }

  @override
  void didUpdateWidget(MyHomeCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.followCharacter && widget.followCharacter) {
      _manualPan = false;
    }
    if (oldWidget.viewportSize != widget.viewportSize ||
        oldWidget.worldSize != widget.worldSize) {
      final oldMin = MyHomeCameraFollow.minZoomFor(
        oldWidget.worldSize,
        oldWidget.viewportSize,
      );
      // A room shown as a whole stays whole after the screen is resized.
      _zoom = _zoom <= oldMin ? minZoom : _clampZoom(_zoom);
      _zoomTarget = null;
      _offset = _clamp(_offset, _zoom);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final world = widget.worldSize;
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: world.width,
        maxWidth: world.width,
        minHeight: world.height,
        maxHeight: world.height,
        child: Transform(
          transform: Matrix4.diagonal3Values(_zoom, _zoom, 1)
            ..setTranslationRaw(-_offset.dx, -_offset.dy, 0),
          child: SizedBox.fromSize(size: world, child: widget.child),
        ),
      ),
    );
  }
}
