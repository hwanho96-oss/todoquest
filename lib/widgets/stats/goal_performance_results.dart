import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../state/goal_record_store.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'goal_performance_view.dart';

/// Number of Monday-based weeks that overlap the month containing [anchorDay].
int weeksOverlappingMonth(DateTime anchorDay) {
  final (monthStart, monthEnd) = GoalRecordStore.periodRange(
    GoalPeriod.month,
    anchorDay,
  );
  final (firstWeek, _) = GoalRecordStore.periodRange(
    GoalPeriod.week,
    monthStart,
  );
  final (lastWeek, _) = GoalRecordStore.periodRange(GoalPeriod.week, monthEnd);
  final days = DateTime.utc(
    lastWeek.year,
    lastWeek.month,
    lastWeek.day,
  ).difference(DateTime.utc(firstWeek.year, firstWeek.month, firstWeek.day));
  return days.inDays ~/ DateTime.daysPerWeek + 1;
}

/// Gauge target of [item] when its performance is viewed over [viewed].
int performanceTarget(GoalItem item, GoalPeriod viewed, DateTime anchorDay) {
  if (item.period == GoalPeriod.week && viewed == GoalPeriod.month) {
    return item.target * weeksOverlappingMonth(anchorDay);
  }
  return item.target;
}

/// Every bundle in order: bundle name heading followed by its item gauges.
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final bundle in state.bundles) ...[
          const SizedBox(height: AppSpacing.statsSectionGap),
          Text(
            bundle.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(color: palette.textPrimary),
          ),
          for (final item in bundle.items) ...[
            const SizedBox(height: AppSpacing.statsCardRowGap),
            GoalPerformanceView(
              key: ValueKey('${bundle.id}_${item.id}'),
              entry: GoalPerformanceEntry(
                bundle: bundle,
                item: item,
                total: state.totalForPeriod(item.id, period, day),
                target: performanceTarget(item, period, day),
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
