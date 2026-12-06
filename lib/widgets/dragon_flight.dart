import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';

/// Occasional parabolic dragon flight between far and near cloud layers.
///
/// Enters from beyond the left edge and leaves beyond the right edge.
class DragonFlight extends StatefulWidget {
  const DragonFlight({super.key});

  @override
  State<DragonFlight> createState() => _DragonFlightState();
}

class _DragonFlightState extends State<DragonFlight>
    with TickerProviderStateMixin {
  final math.Random _random = math.Random();

  late final AnimationController _waitController;
  late final AnimationController _flightController;
  late final AnimationController _flapController;
  late final Animation<double> _flightProgress;

  bool _flying = false;
  bool _firstWait = true;
  Size _sceneSize = Size.zero;

  static double get _displayWidth =>
      AppSpacing.dragonFrameWidth * AppSpacing.dragonScale;
  static double get _displayHeight =>
      AppSpacing.dragonFrameHeight * AppSpacing.dragonScale;

  @override
  void initState() {
    super.initState();
    // preserve: with OS "reduce motion" on, normal controllers run at 5%
    // duration (10 s flight → 0.5 s, 60 s wait → 3 s).
    _waitController = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    );
    _flightController = AnimationController(
      vsync: this,
      duration: AppDurations.dragonFlightDuration,
      animationBehavior: AnimationBehavior.preserve,
    );
    _flapController = AnimationController(
      vsync: this,
      duration: AppDurations.dragonFrameDuration *
          AppSpacing.dragonFrameCount,
      animationBehavior: AnimationBehavior.preserve,
    );
    _flightProgress = CurvedAnimation(
      parent: _flightController,
      curve: AppDurations.dragonFlightCurve,
    );

    _waitController.addStatusListener(_onWaitStatus);
    _flightController.addStatusListener(_onFlightStatus);

    // Defer first schedule until we know the scene size.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleNextWait();
    });
  }

  @override
  void dispose() {
    _waitController.removeStatusListener(_onWaitStatus);
    _flightController.removeStatusListener(_onFlightStatus);
    _waitController.dispose();
    _flightController.dispose();
    _flapController.dispose();
    super.dispose();
  }

  void _onWaitStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _startFlight();
  }

  void _onFlightStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _flapController.stop();
    setState(() => _flying = false);
    _flightController.reset();
    _scheduleNextWait();
  }

  Duration _randomInterval({required bool first}) {
    final min = first
        ? AppDurations.dragonFirstAppearMinInterval
        : AppDurations.dragonAppearMinInterval;
    final max = first
        ? AppDurations.dragonFirstAppearMaxInterval
        : AppDurations.dragonAppearMaxInterval;
    final span = max.inMilliseconds - min.inMilliseconds;
    final ms = min.inMilliseconds +
        (span <= 0 ? 0 : _random.nextInt(span + 1));
    return Duration(milliseconds: ms);
  }

  void _scheduleNextWait() {
    final first = _firstWait;
    _firstWait = false;
    final interval = _randomInterval(first: first);
    _waitController.duration = interval;
    _waitController
      ..reset()
      ..forward();
  }

  void _startFlight() {
    if (_sceneSize == Size.zero) {
      _scheduleNextWait();
      return;
    }
    setState(() => _flying = true);
    _flapController.repeat();
    _flightController
      ..reset()
      ..forward();
  }

  (Offset, Offset, Offset) _controlPoints() {
    final offscreen = _displayWidth * AppSpacing.dragonPathOffscreenWidths;
    final p0 = Offset(
      -offscreen,
      _sceneSize.height * AppSpacing.dragonPathStartYFactor,
    );
    final p1 = Offset(
      _sceneSize.width * AppSpacing.dragonPathPeakXFactor,
      _sceneSize.height * AppSpacing.dragonPathPeakYFactor,
    );
    final p2 = Offset(
      _sceneSize.width + offscreen,
      _sceneSize.height * AppSpacing.dragonPathEndYFactor,
    );
    return (p0, p1, p2);
  }

  Offset _pointOnPath(double t) {
    final (p0, p1, p2) = _controlPoints();
    final mt = 1 - t;
    return p0 * (mt * mt) + p1 * (2 * mt * t) + p2 * (t * t);
  }

  Offset _tangentOnPath(double t) {
    final (p0, p1, p2) = _controlPoints();
    return (p1 - p0) * (2 * (1 - t)) + (p2 - p1) * (2 * t);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          _sceneSize = Size(constraints.maxWidth, constraints.maxHeight);
          final displayW = _displayWidth;
          final displayH = _displayHeight;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              if (_flying)
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _flightProgress,
                    _flapController,
                  ]),
                  builder: (context, _) {
                    final t = _flightProgress.value;
                    final pos = _pointOnPath(t);
                    final tangent = _tangentOnPath(t);
                    var angle = math.atan2(tangent.dy, tangent.dx);
                    angle = angle.clamp(
                      -AppSpacing.dragonMaxTilt,
                      AppSpacing.dragonMaxTilt,
                    );
                    final frameIndex =
                        (_flapController.value * AppSpacing.dragonFrameCount)
                                .floor() %
                            AppSpacing.dragonFrameCount;

                    return Positioned(
                      left: pos.dx - displayW / 2,
                      top: pos.dy - displayH / 2,
                      width: displayW,
                      height: displayH,
                      child: Transform.rotate(
                        angle: angle,
                        child: _DragonSpriteFrame(
                          frameIndex: frameIndex,
                          width: displayW,
                          height: displayH,
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DragonSpriteFrame extends StatelessWidget {
  const _DragonSpriteFrame({
    required this.frameIndex,
    required this.width,
    required this.height,
  });

  final int frameIndex;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final stripWidth = width * AppSpacing.dragonFrameCount;
    return ClipRect(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: -frameIndex * width,
              top: 0,
              width: stripWidth,
              height: height,
              child: Image.asset(
                ArtAssets.dragonSilhouettePath,
                width: stripWidth,
                height: height,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) {
                  return SizedBox(width: width, height: height);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
