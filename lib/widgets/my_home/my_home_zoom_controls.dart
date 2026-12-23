import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'my_home_camera.dart';

/// Small zoom buttons: zoom in, zoom out, and show the whole room.
class MyHomeZoomControls extends StatelessWidget {
  const MyHomeZoomControls({
    super.key,
    required this.cameraKey,
    required this.canZoom,
  });

  final GlobalKey<MyHomeCameraState> cameraKey;

  /// Checked on tap; false while dragging or while an overlay is open.
  final bool Function() canZoom;

  /// Next zoom after multiplying [current] by [factor], stopping at the
  /// default zoom instead of jumping over it or landing just beside it.
  static double nextZoom(double current, double factor) {
    const normal = AppSpacing.myHomeDefaultZoom;
    final next = current * factor;
    final crosses = (current - normal) * (next - normal) < 0;
    final near = (next - normal).abs() < AppSpacing.myHomeZoomSnapRange;
    return current != normal && (crosses || near) ? normal : next;
  }

  void _zoomTo(double Function(MyHomeCameraState camera) target) {
    final camera = cameraKey.currentState;
    if (camera == null || !canZoom()) return;
    camera.setZoom(target(camera), animate: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const step = AppSpacing.myHomeZoomButtonStep;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeOverlayButton,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(
          color: AppColors.myHomeOutline,
          width: AppSpacing.myHomeOutlineWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        // Temporary Material icons until the pixel zoom icons are ready.
        children: [
          _ZoomButton(
            icon: Icons.add,
            label: l10n.myHomeZoomIn,
            onTap: () => _zoomTo((c) => nextZoom(c.targetZoom, step)),
          ),
          _ZoomButton(
            icon: Icons.remove,
            label: l10n.myHomeZoomOut,
            onTap: () => _zoomTo((c) => nextZoom(c.targetZoom, 1 / step)),
          ),
          _ZoomButton(
            icon: Icons.fit_screen,
            label: l10n.myHomeZoomWhole,
            onTap: () => _zoomTo((c) => c.minZoom),
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppSpacing.myHomeTopButtonHeight,
            child: Icon(
              icon,
              size: AppSpacing.myHomeOverlayIconSize,
              color: AppColors.inkPixel,
            ),
          ),
        ),
      ),
    );
  }
}
