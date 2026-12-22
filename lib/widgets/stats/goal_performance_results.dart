import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'goal_performance_view.dart';

/// Bundles in order: bundle name heading followed by item gauges whose
/// [GoalItem.period] matches the viewed weekly or monthly performance.
class GoalPerformanceResults extends StatelessWidget {
  const GoalPerformanceResults({
    super.key,
    required this.period,
    required this.day,
  });

  /// Weekly or monthly view chosen by the user.
  final GoalPeriod period;

  /// Day selected on the calendar; the viewed period contains this day.
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final palette = state.palette;

    final groups = [
      for (final bundle in state.bundles)
        if (bundle.items.any((item) => item.period == period))
          (
            bundle,
            [
              for (final item in bundle.items)
                if (item.period == period) item,
            ],
          ),
    ];

    if (groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.formLabelGap),
        child: Text(
          period == GoalPeriod.week
              ? l10n.statsNoWeeklyGoalItems
              : l10n.statsNoMonthlyGoalItems,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.formInput.copyWith(color: palette.textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (bundle, items) in groups) ...[
          const SizedBox(height: AppSpacing.statsSectionGap),
          Text(
            bundle.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(color: palette.textPrimary),
          ),
          for (final item in items) ...[
            const SizedBox(height: AppSpacing.statsCardRowGap),
            GoalPerformanceView(
              key: ValueKey('${bundle.id}_${item.id}'),
              entry: GoalPerformanceEntry(
                bundle: bundle,
                item: item,
                total: state.totalForPeriod(item.id, period, day),
                target: item.target,
                unit: bundle.kind == GoalKind.time
                    ? l10n.bundleMinutes
                    : item.unit,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
