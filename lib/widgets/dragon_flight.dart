import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Occasional parabolic dragon flight between far and near cloud layers.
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

  final List<_PuffBurst> _puffs = <_PuffBurst>[];
  bool _flying = false;
  bool _firstWait = true;
  Size _sceneSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _waitController = AnimationController(vsync: this);
    _flightController = AnimationController(
      vsync: this,
      duration: AppDurations.dragonFlightDuration,
    );
    _flapController = AnimationController(
      vsync: this,
      duration: AppDurations.dragonFrameDuration *
          AppSpacing.dragonFrameCount,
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
    for (final puff in _puffs) {
      puff.controller.dispose();
    }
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
    final end = _pointOnPath(1);
    _spawnPuff(end);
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
    final start = _pointOnPath(0);
    _spawnPuff(start);
    setState(() => _flying = true);
    _flapController.repeat();
    _flightController
      ..reset()
      ..forward();
  }

  Offset _pointOnPath(double t) {
    final p0 = Offset(
      _sceneSize.width * AppSpacing.dragonPathStartXFactor,
      _sceneSize.height * AppSpacing.dragonPathStartYFactor,
    );
    final p1 = Offset(
      _sceneSize.width * AppSpacing.dragonPathPeakXFactor,
      _sceneSize.height * AppSpacing.dragonPathPeakYFactor,
    );
    final p2 = Offset(
      _sceneSize.width * AppSpacing.dragonPathEndXFactor,
      _sceneSize.height * AppSpacing.dragonPathEndYFactor,
    );
    final mt = 1 - t;
    return p0 * (mt * mt) + p1 * (2 * mt * t) + p2 * (t * t);
  }

  Offset _tangentOnPath(double t) {
    final p0 = Offset(
      _sceneSize.width * AppSpacing.dragonPathStartXFactor,
      _sceneSize.height * AppSpacing.dragonPathStartYFactor,
    );
    final p1 = Offset(
      _sceneSize.width * AppSpacing.dragonPathPeakXFactor,
      _sceneSize.height * AppSpacing.dragonPathPeakYFactor,
    );
    final p2 = Offset(
      _sceneSize.width * AppSpacing.dragonPathEndXFactor,
      _sceneSize.height * AppSpacing.dragonPathEndYFactor,
    );
    return (p1 - p0) * (2 * (1 - t)) + (p2 - p1) * (2 * t);
  }

  void _spawnPuff(Offset origin) {
    final controller = AnimationController(
      vsync: this,
      duration: AppDurations.dragonPuffDuration,
    );
    final angles = List<double>.generate(
      AppSpacing.dragonPuffCount,
      (_) => _random.nextDouble() * math.pi * 2,
    );
    final burst = _PuffBurst(
      origin: origin,
      angles: angles,
      controller: controller,
    );
    controller.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      if (!mounted) return;
      setState(() {
        _puffs.remove(burst);
      });
      controller.dispose();
    });
    setState(() => _puffs.add(burst));
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          _sceneSize = Size(constraints.maxWidth, constraints.maxHeight);
          final displayW =
              AppSpacing.dragonFrameWidth * AppSpacing.dragonScale;
          final displayH =
              AppSpacing.dragonFrameHeight * AppSpacing.dragonScale;
          final puffSize =
              math.min(_sceneSize.width, _sceneSize.height) *
                  AppSpacing.dragonPuffSizeFactor;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              ..._puffs.map(
                (puff) => AnimatedBuilder(
                  animation: puff.controller,
                  builder: (context, _) {
                    final t = Curves.easeOut.transform(puff.controller.value);
                    return Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        for (var i = 0; i < puff.angles.length; i++)
                          _buildPuffPiece(
                            origin: puff.origin,
                            angle: puff.angles[i],
                            t: t,
                            size: puffSize,
                          ),
                      ],
                    );
                  },
                ),
              ),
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

  Widget _buildPuffPiece({
    required Offset origin,
    required double angle,
    required double t,
    required double size,
  }) {
    final spread =
        math.min(_sceneSize.width, _sceneSize.height) *
            AppSpacing.dragonPuffSpreadFactor *
            t;
    final dx = math.cos(angle) * spread;
    final dy = math.sin(angle) * spread;
    final scale = AppSpacing.dragonPuffStartScale +
        (AppSpacing.dragonPuffEndScale - AppSpacing.dragonPuffStartScale) * t;
    final opacity = (1 - t).clamp(0.0, 1.0);

    return Positioned(
      left: origin.dx + dx - size / 2,
      top: origin.dy + dy - size / 2,
      width: size,
      height: size,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: ClipOval(
            child: SafeAssetImage(
              assetPath: ArtAssets.cloudLayerPath,
              label: 'cloud puff',
              fit: BoxFit.cover,
              width: size,
              height: size,
              filterQuality: FilterQuality.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _PuffBurst {
  _PuffBurst({
    required this.origin,
    required this.angles,
    required this.controller,
  });

  final Offset origin;
  final List<double> angles;
  final AnimationController controller;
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
