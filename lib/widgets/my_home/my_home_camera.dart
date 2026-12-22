import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';

/// Camera offset math for the oversized My Home room world.
class MyHomeCameraFollow {
  const MyHomeCameraFollow._();

  /// Keeps [offset] inside the world so empty space outside it never shows.
  static Offset clampOffset(Offset offset, Size world, Size viewport) {
    final maxX = math.max(0.0, world.width - viewport.width);
    final maxY = math.max(0.0, world.height - viewport.height);
    return Offset(
      offset.dx.clamp(0.0, maxX).toDouble(),
      offset.dy.clamp(0.0, maxY).toDouble(),
    );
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
  static Offset targetFor({
    required double u,
    required double v,
    required Size world,
    required Size viewport,
  }) {
    final maxX = math.max(0.0, world.width - viewport.width);
    final maxY = math.max(0.0, world.height - viewport.height);
    return clampOffset(
      Offset(offsetForCoord(u, maxX), offsetForCoord(v, maxY)),
      world,
      viewport,
    );
  }

  /// Eases [current] toward [target] over [elapsed].
  static Offset smooth(Offset current, Offset target, Duration elapsed) {
    final tau = AppDurations.myHomeCameraFollowTime.inMicroseconds;
    if (tau <= 0 || elapsed <= Duration.zero) return current;
    final alpha = 1 - math.exp(-elapsed.inMicroseconds / tau);
    final next = Offset.lerp(current, target, alpha)!;
    if ((next - target).distance < 0.05) return target;
    return next;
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

/// State of [MyHomeCamera], including manual panning while follow is off.
class MyHomeCameraState extends State<MyHomeCamera>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late Offset _offset;
  Duration _lastTick = Duration.zero;
  bool _initialized = false;
  bool _manualPan = false;

  @override
  void initState() {
    super.initState();
    _offset = _initialOffset();
    _initialized = true;
    _ticker = createTicker(_onTick)..start();
  }

  Offset _initialOffset() {
    return MyHomeCameraFollow.targetFor(
      u: widget.characterU,
      v: widget.characterV,
      world: widget.worldSize,
      viewport: widget.viewportSize,
    );
  }

  /// Current camera offset inside the world.
  Offset get offset => _offset;

  /// Moves the camera by the finger [delta], including the first slide that
  /// switches the character into auto mode.
  ///
  /// Dragging the finger moves the room with it, and the result stays inside
  /// the world bounds.
  void panBy(Offset delta) {
    _manualPan = true;
    final next = MyHomeCameraFollow.clampOffset(
      _offset - delta,
      widget.worldSize,
      widget.viewportSize,
    );
    if (next == _offset) return;
    setState(() => _offset = next);
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    if (!widget.followCharacter || _manualPan) {
      final clamped = MyHomeCameraFollow.clampOffset(
        _offset,
        widget.worldSize,
        widget.viewportSize,
      );
      if (clamped != _offset) setState(() => _offset = clamped);
      return;
    }
    final target = MyHomeCameraFollow.targetFor(
      u: widget.characterU,
      v: widget.characterV,
      world: widget.worldSize,
      viewport: widget.viewportSize,
    );
    final next = MyHomeCameraFollow.clampOffset(
      MyHomeCameraFollow.smooth(_offset, target, dt),
      widget.worldSize,
      widget.viewportSize,
    );
    if ((next - _offset).distance > 0.01) {
      setState(() => _offset = next);
    }
  }

  @override
  void didUpdateWidget(MyHomeCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.followCharacter && widget.followCharacter) {
      _manualPan = false;
    }
    if (!_initialized ||
        oldWidget.viewportSize != widget.viewportSize ||
        oldWidget.worldSize != widget.worldSize) {
      _offset = MyHomeCameraFollow.clampOffset(
        _offset,
        widget.worldSize,
        widget.viewportSize,
      );
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offset = MyHomeCameraFollow.clampOffset(
      _offset,
      widget.worldSize,
      widget.viewportSize,
    );
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: widget.worldSize.width,
        maxWidth: widget.worldSize.width,
        minHeight: widget.worldSize.height,
        maxHeight: widget.worldSize.height,
        child: Transform.translate(
          offset: Offset(-offset.dx, -offset.dy),
          child: SizedBox(
            width: widget.worldSize.width,
            height: widget.worldSize.height,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
