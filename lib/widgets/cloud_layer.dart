import 'package:flutter/material.dart';

import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Horizontally drifting cloud sheet (seamless two-tile loop).
class CloudLayer extends StatefulWidget {
  const CloudLayer({
    super.key,
    this.durationFactor = 1,
    this.opacity = AppSpacing.cloudNearOpacity,
  });

  /// Multiplier on [AppDurations.cloudDriftDuration] (higher = slower).
  final double durationFactor;

  final double opacity;

  @override
  State<CloudLayer> createState() => _CloudLayerState();
}

class _CloudLayerState extends State<CloudLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final ms = (AppDurations.cloudDriftDuration.inMilliseconds *
            widget.durationFactor)
        .round();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ms),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ClipRect(
        child: Opacity(
          opacity: widget.opacity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight *
                  AppSpacing.cloudLayerHeightFactor;
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: w,
                  height: h,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final dx = -_controller.value * w;
                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: dx,
                            top: 0,
                            width: w,
                            height: h,
                            child: child!,
                          ),
                          Positioned(
                            left: dx + w,
                            top: 0,
                            width: w,
                            height: h,
                            child: child,
                          ),
                        ],
                      );
                    },
                    child: SafeAssetImage(
                      assetPath: ArtAssets.cloudLayerPath,
                      label: 'clouds',
                      fit: BoxFit.cover,
                      width: w,
                      height: h,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
