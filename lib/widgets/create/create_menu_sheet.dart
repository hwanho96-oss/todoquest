import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../glass_card.dart';
import '../safe_asset_image.dart';

enum _CreateMenuChoice { task, bundle }

/// Plus-button menu: pick "create task" or "create goal bundle".
///
/// Navigation runs on the caller's router after the sheet has closed.
Future<void> showCreateMenuSheet(BuildContext context) async {
  final router = GoRouter.of(context);
  final choice = await showModalBottomSheet<_CreateMenuChoice>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.islandSelectDim,
    elevation: 0,
    sheetAnimationStyle: const AnimationStyle(
      duration: AppDurations.createMenuSheetDuration,
      reverseDuration: AppDurations.createMenuSheetDuration,
    ),
    builder: (sheetContext) => const _CreateMenuSheet(),
  );
  switch (choice) {
    case _CreateMenuChoice.task:
      router.push('/create');
    case _CreateMenuChoice.bundle:
      router.push('/create/bundle');
    case null:
      break;
  }
}

class _CreateMenuSheet extends StatelessWidget {
  const _CreateMenuSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return GlassCard(
      color: AppColors.cardTeal20,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheetTop),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.createMenuPaddingH,
            right: AppSpacing.createMenuPaddingH,
            top: AppSpacing.createMenuPaddingTop,
            bottom: AppSpacing.createMenuPaddingBottom + bottomSafe,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: AppSpacing.createMenuHandleWidth,
                  height: AppSpacing.handleHeight,
                  decoration: BoxDecoration(
                    color: AppColors.white50,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusHandle,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.createMenuGap),
              _CreateMenuRow(
                iconAsset: ArtAssets.iconCheckOn,
                label: l10n.createMenuTask,
                onTap: () => Navigator.of(context).pop(_CreateMenuChoice.task),
              ),
              const SizedBox(height: AppSpacing.createMenuGap),
              _CreateMenuRow(
                iconAsset: ArtAssets.tabAnalysis,
                label: l10n.createMenuBundle,
                onTap: () =>
                    Navigator.of(context).pop(_CreateMenuChoice.bundle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateMenuRow extends StatelessWidget {
  const _CreateMenuRow({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      splashColor: AppColors.white12,
      highlightColor: AppColors.white12,
      child: SizedBox(
        height: AppSpacing.createMenuRowHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.createMenuRowPaddingH,
          ),
          child: Row(
            children: [
              SafeAssetImage(
                assetPath: iconAsset,
                label: label,
                width: AppSpacing.createMenuIconSize,
                height: AppSpacing.createMenuIconSize,
              ),
              const SizedBox(width: AppSpacing.createMenuIconGap),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formButton.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
