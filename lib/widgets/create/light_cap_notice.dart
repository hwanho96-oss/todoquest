import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';

/// One-line notice above the create-task form when today's light power cap
/// can no longer be earned.
class LightCapNotice extends StatelessWidget {
  const LightCapNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeAssetImage(
            assetPath: ArtAssets.iconSparkleGold,
            label: 'sparkle',
            width: AppSpacing.formIconSize,
            height: AppSpacing.formIconSize,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.formInput.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
