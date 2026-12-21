import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../glass_card.dart';
import '../swipe_delete_item.dart';

/// "Goal bundles" section at the bottom of the expanded task sheet.
/// Each bundle row can be removed with a left swipe.
class ExpandedGoalBundles extends StatelessWidget {
  const ExpandedGoalBundles({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final bundles = state.bundles;
    if (bundles.isEmpty) return const SizedBox.shrink();

    final cardGap =
        MediaQuery.sizeOf(context).height * AppSpacing.cardGapExpandedFactor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: cardGap),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.homeBundleSection,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sectionLabel.copyWith(
                    color: AppColors.section,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sheetSectionGap),
              const Expanded(
                child: ColoredBox(
                  color: AppColors.sectionLine,
                  child: SizedBox(height: 1),
                ),
              ),
            ],
          ),
        ),
        for (final bundle in bundles)
          SwipeDeleteItem(
            key: ValueKey<String>('swipe_bundle_${bundle.id}'),
            cardWidthFactor: AppSpacing.cardWidthFactor,
            onDelete: () =>
                context.read<AppState>().deleteGoalBundle(bundle.id),
            child: _BundleRow(bundle: bundle),
          ),
      ],
    );
  }
}

class _BundleRow extends StatelessWidget {
  const _BundleRow({required this.bundle});

  final GoalBundle bundle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final listGap = size.height * AppSpacing.cardGapExpandedFactor;
    final inset = size.width * AppSpacing.cardCheckLeftFactor;

    return Padding(
      padding: EdgeInsets.only(bottom: listGap),
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: size.width * AppSpacing.cardWidthFactor,
          height: size.height * AppSpacing.cardHeightFactor,
          child: GlassCard(
            color: AppColors.cardTeal20,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    bundle.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.statsItemCount(bundle.items.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.cardMemo.copyWith(
                      color: AppColors.subtitle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
