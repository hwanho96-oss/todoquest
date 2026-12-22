import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';

/// Lifts, sways, and lands the My Home character while it is carried.
class MyHomeCarrySway extends StatefulWidget {
  const MyHomeCarrySway({
    super.key,
    required this.carried,
    required this.horizontalDelta,
    required this.movementId,
    required this.child,
  });

  final bool carried;

  /// Latest horizontal finger movement in logical pixels.
  final double horizontalDelta;

  /// Changes on every drag update so repeated movement amounts still apply.
  final int movementId;
  final Widget child;

  @override
  State<MyHomeCarrySway> createState() => _MyHomeCarrySwayState();
}

class _MyHomeCarrySwayState extends State<MyHomeCarrySway>
    with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final AnimationController _landing = AnimationController(
    vsync: this,
    duration: AppDurations.myHomeCarryLanding,
    value: 0,
  );

  double _angle = 0;
  double _angularVelocity = 0;
  double _pendingImpulse = 0;
  double _time = 0;
  Duration _lastTick = Duration.zero;
  double _lift = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    if (widget.carried) {
      _lift = 1;
      _ticker.start();
    }
    _landing.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(MyHomeCarrySway oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.carried && !oldWidget.carried) {
      _lift = 1;
      _landing.stop();
      _landing.value = 0;
      _lastTick = Duration.zero;
      if (!_ticker.isActive) _ticker.start();
    } else if (!widget.carried && oldWidget.carried) {
      _landing.forward(from: 0);
      if (!_ticker.isActive) {
        _lastTick = Duration.zero;
        _ticker.start();
      }
    }
    if (widget.carried && widget.movementId != oldWidget.movementId) {
      // Moving right makes the hanging body lag toward the left.
      _pendingImpulse += widget.horizontalDelta * AppSpacing.myHomeCarryInertia;
    }
  }

  void _onTick(Duration elapsed) {
    final rawDt = _lastTick == Duration.zero
        ? 1 / 60
        : (elapsed - _lastTick).inMicroseconds / 1000000;
    _lastTick = elapsed;
    final dt = rawDt.clamp(0.0, 1 / 30);
    _time += dt;

    if (widget.carried) {
      final idle =
          AppSpacing.myHomeCarryIdleSway *
          math.sin(_time * AppSpacing.myHomeCarryIdleFrequency);
      final acceleration =
          -AppSpacing.myHomeCarryStiffness * _angle -
          AppSpacing.myHomeCarryDamping * _angularVelocity +
          idle;
      _angularVelocity += acceleration * dt + _pendingImpulse;
      _pendingImpulse = 0;
      _angle = (_angle + _angularVelocity * dt).clamp(
        -AppSpacing.myHomeCarryMaxAngle,
        AppSpacing.myHomeCarryMaxAngle,
      );
    } else {
      _pendingImpulse = 0;
      _angularVelocity +=
          (-AppSpacing.myHomeCarryStiffness * _angle -
              AppSpacing.myHomeCarryDamping * 2 * _angularVelocity) *
          dt;
      _angle += _angularVelocity * dt;
      _lift = 1 - Curves.easeIn.transform(_landing.value);
      if (_landing.isCompleted &&
          _angle.abs() < 0.002 &&
          _angularVelocity.abs() < 0.01) {
        _angle = 0;
        _angularVelocity = 0;
        _ticker.stop();
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _landing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lift = widget.carried ? 1.0 : _lift;
    final shadowVisible = lift > 0.01;
    return LayoutBuilder(
      builder: (context, constraints) {
        final shadowWidth =
            constraints.maxWidth * AppSpacing.myHomeCarryShadowWidthFactor;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            if (shadowVisible)
              Positioned(
                bottom: 0,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: AppSpacing.myHomeCarryShadowOpacity * lift,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.myHomeOutline,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.myHomeCarryShadowHeight,
                        ),
                      ),
                      child: SizedBox(
                        width: shadowWidth,
                        height: AppSpacing.myHomeCarryShadowHeight,
                      ),
                    ),
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(0, -AppSpacing.myHomeCarryLift * lift),
              child: Transform.rotate(
                angle: _angle,
                alignment: Alignment.topCenter,
                child: widget.child,
              ),
            ),
          ],
        );
      },
    );
  }
}
