import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';

/// My Home overlay: light power on the left, decorate and settings on the right.
class MyHomeTopBar extends StatelessWidget {
  const MyHomeTopBar({super.key, required this.onDecorate});

  final VoidCallback onDecorate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gold = context.watch<AppState>().gold;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          0,
        ),
        child: Row(
          children: [
            Flexible(
              child: _Pill(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SafeAssetImage(
                      assetPath: ArtAssets.iconSparkleGold,
                      label: 'sparkle',
                      width: AppSpacing.rewardPillIconSize,
                      height: AppSpacing.rewardPillIconSize,
                    ),
                    const SizedBox(width: AppSpacing.rewardPillGap),
                    Flexible(
                      child: Text(
                        '$gold',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.textOnGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Flexible(
              child: _Pill(
                onTap: onDecorate,
                label: l10n.myHomeDecorate,
                child: Text(
                  l10n.myHomeDecorate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkPixel,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _Pill(
              onTap: () => context.push('/settings'),
              label: l10n.myHomeSettings,
              child: Semantics(
                label: l10n.myHomeSettings,
                child: const Icon(
                  // Temporary Material gear until a pixel settings icon is used here.
                  Icons.settings,
                  size: AppSpacing.myHomeOverlayIconSize,
                  color: AppColors.inkPixel,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.onTap, this.label});

  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeOverlayButton,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.myHomeOutline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.myHomeTopButtonHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );
    if (onTap == null) return pill;
    return Tooltip(
      message: label ?? '',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: pill,
      ),
    );
  }
}
