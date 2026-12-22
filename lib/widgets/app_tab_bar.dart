import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'glass_card.dart';
import 'safe_asset_image.dart';

/// Floating glass tab pill shared by the main shell.
///
/// Visual only: no selected indicator, no labels (semantics keep a11y names).
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.labels,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// Localized tab names for semantics / tooltips (not painted).
  final List<String> labels;

  /// Pixel icons in tab order. Null entries use [fallbackIcons].
  static const List<String?> _assets = [
    ArtAssets.tabHome,
    null, // Social pixel icon is not in assets yet.
    ArtAssets.tabAnalysis,
    null, // My Home pixel icon is not in assets yet.
  ];

  /// Temporary Material icons for tabs without pixel art.
  static const List<IconData?> fallbackIcons = [
    null,
    Icons.groups,
    null,
    Icons.cottage,
  ];

  @override
  Widget build(BuildContext context) {
    assert(labels.length == _assets.length);

    final width = MediaQuery.sizeOf(context).width;
    final iconSize = width * AppSpacing.tabBarIconSizeFactor;
    final gap = width * AppSpacing.tabBarIconGapFactor;

    return GlassCard(
      color: AppColors.tabBar,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      blurSigma: AppSpacing.tabBarBlurSigma,
      border: Border.all(color: AppColors.tabBarStroke, width: 1),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.tabBarPaddingLeft,
        AppSpacing.tabBarPaddingTop,
        AppSpacing.tabBarPaddingRight,
        AppSpacing.tabBarPaddingBottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _assets.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            _TabBarIcon(
              assetPath: _assets[i],
              fallbackIcon: fallbackIcons[i],
              label: labels[i],
              size: iconSize,
              selected: i == selectedIndex,
              onTap: () => onDestinationSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _TabBarIcon extends StatelessWidget {
  const _TabBarIcon({
    required this.assetPath,
    required this.fallbackIcon,
    required this.label,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final String? assetPath;
  final IconData? fallbackIcon;
  final String label;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    final Widget icon;
    if (path != null) {
      icon = SafeAssetImage(
        assetPath: path,
        label: label,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    } else {
      icon = SizedBox(
        width: size,
        height: size,
        child: Icon(
          fallbackIcon ?? Icons.circle_outlined,
          size: size * AppSpacing.tabBarFallbackIconFactor,
          color: AppColors.inkPixel,
        ),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: icon,
        ),
      ),
    );
  }
}
