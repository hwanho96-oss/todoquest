import 'package:flutter/material.dart';

import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Home create button: wood plus image only (no Material FAB circle).
class WoodPlusButton extends StatelessWidget {
  const WoodPlusButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox.expand(
            child: SafeAssetImage(
              assetPath: ArtAssets.iconPlusWood,
              label: tooltip,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
