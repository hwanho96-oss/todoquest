import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../create/form_round_icon_button.dart';
import '../glass_card.dart';
import '../task_pages/task_progress_bar.dart';
import 'goal_timer_button.dart';

/// One goal item's progress for the period around [day], with − / + (and a
/// stopwatch for time goals) editing [day]'s record.
class GoalResultCard extends StatelessWidget {
  const GoalResultCard({
    super.key,
    required this.item,
    required this.kind,
    required this.day,
  });

  final GoalItem item;
  final GoalKind kind;

  /// Selected calendar day (date only).
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final palette = appState.palette;
    final today = appState.dayClock.today();
    final isTime = kind == GoalKind.time;
    final unit = isTime ? l10n.bundleMinutes : item.unit;

    final total = appState.periodTotal(item, day);
    final dayValue = appState.recordedOn(item.id, day);
    final achieved = total >= item.target;
    final editable = !day.isAfter(today);
    final isToday = day == today;

    void add(int delta) =>
        context.read<AppState>().addGoalRecord(item, day, delta, kind: kind);

    return GlassCard(
      color: palette.groupBg,
      border: Border.all(color: AppColors.sheetStroke),
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      padding: const EdgeInsets.all(AppSpacing.formCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (achieved) ...[
                const SizedBox(width: AppSpacing.statsControlGap),
                Flexible(child: _AchievedPill(label: l10n.statsAchieved)),
              ],
            ],
          ),
          Text(
            item.period == GoalPeriod.week
                ? l10n.statsThisWeek
                : l10n.statsThisMonth,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.statsCardRowGap),
          Text(
            '$total / ${item.target} $unit',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.statsCardRowGap),
          TaskProgressBar(value: item.target > 0 ? total / item.target : 0),
          const SizedBox(height: AppSpacing.statsCardRowGap),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${MaterialLocalizations.of(context).formatShortMonthDay(day)}'
                  ' · $dayValue $unit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formInput.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              FormRoundIconButton(
                icon: Icons.remove,
                semanticLabel: l10n.a11yDecrease,
                onPressed: editable && dayValue > 0
                    ? () => add(-item.step)
                    : null,
              ),
              const SizedBox(width: AppSpacing.statsControlGap),
              FormRoundIconButton(
                icon: Icons.add,
                semanticLabel: l10n.a11yIncrease,
                onPressed: editable ? () => add(item.step) : null,
              ),
              if (isTime) ...[
                const SizedBox(width: AppSpacing.statsControlGap),
                Flexible(
                  child: GoalTimerButton(item: item, enabled: isToday),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AchievedPill extends StatelessWidget {
  const _AchievedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return Container(
      height: AppSpacing.statsAchievedPillHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.statsTimerButtonPaddingH,
      ),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: palette.accent,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.reward.copyWith(color: palette.accentText),
      ),
    );
  }
}
