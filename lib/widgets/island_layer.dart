import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';

/// Stage host for the island + party. Applies a gentle vertical bob.
///
/// Rest layout (offset 0) matches the pre-bob positions of its [child].
class IslandLayer extends StatefulWidget {
  const IslandLayer({super.key, required this.child});

  /// Full-scene [Stack] content that should bob together (island + party).
  final Widget child;

  @override
  State<IslandLayer> createState() => _IslandLayerState();
}

class _IslandLayerState extends State<IslandLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.islandBobDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amplitude = AppSpacing.islandBobAmplitude;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi;
        final dy = math.sin(t) * amplitude;
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
