import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'safe_asset_image.dart';

/// Home top bar: island name on the left, adventure day + gold on the right.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.palette});

  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final islandName = state.islandName ?? l10n.defaultIslandName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              islandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title.copyWith(color: palette.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _HeaderStat(
            iconPath: ArtAssets.iconBook,
            iconLabel: 'book',
            text: l10n.adventureDay(state.adventureDay),
            color: palette.textPrimary,
          ),
          const SizedBox(width: AppSpacing.md),
          _HeaderStat(
            iconPath: ArtAssets.iconSparkleGold,
            iconLabel: 'gold',
            text: '${state.gold}',
            color: palette.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.iconPath,
    required this.iconLabel,
    required this.text,
    required this.color,
  });

  final String iconPath;
  final String iconLabel;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SafeAssetImage(
          assetPath: iconPath,
          label: iconLabel,
          width: AppSpacing.headerIconSize,
          height: AppSpacing.headerIconSize,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: AppTextStyles.caption.copyWith(color: color),
        ),
      ],
    );
  }
}
