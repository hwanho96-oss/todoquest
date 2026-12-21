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
import '../stats/goal_timer_button.dart';
import 'task_progress_bar.dart';

/// One goal item on the collapsed home analysis page.
///
/// Height fills the collapsed list viewport minus the collapsed card gap, so
/// one card is visible at a time. − / + change today's record by [GoalItem.step].
class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({super.key, required this.bundle, required this.item});

  final GoalBundle bundle;
  final GoalItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final size = MediaQuery.sizeOf(context);
    final today = state.dayClock.today();
    final isTime = bundle.kind == GoalKind.time;
    final unit = isTime ? l10n.bundleMinutes : item.unit;
    final total = state.periodTotal(item, today);
    final dayValue = state.recordedOn(item.id, today);
    final period = item.period == GoalPeriod.week
        ? l10n.statsThisWeek
        : l10n.statsThisMonth;

    final cardWidth = size.width * AppSpacing.cardWidthFactor;
    final cardHeight =
        AppSpacing.collapsedTaskListHeight(size.height) -
        size.height * AppSpacing.cardGapCollapsedFactor;
    final listGap = size.height * AppSpacing.cardGapCollapsedFactor;

    void add(int delta) => context.read<AppState>().addGoalRecord(
      item,
      today,
      delta,
      kind: bundle.kind,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: listGap),
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: GlassCard(
            color: AppColors.cardTeal20,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: bundle.name,
                        style: AppTextStyles.cardMemo.copyWith(
                          color: AppColors.subtitle,
                        ),
                      ),
                      TextSpan(
                        text: ' · ',
                        style: AppTextStyles.cardMemo.copyWith(
                          color: AppColors.subtitle,
                        ),
                      ),
                      TextSpan(
                        text: item.name,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Text(
                  '$period $total / ${item.target} $unit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTime.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.statsCardRowGap),
                TaskProgressBar(
                  value: item.target > 0 ? total / item.target : 0,
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FormRoundIconButton(
                      icon: Icons.remove,
                      semanticLabel: l10n.a11yDecrease,
                      onPressed: dayValue > 0 ? () => add(-item.step) : null,
                    ),
                    const SizedBox(width: AppSpacing.statsControlGap),
                    FormRoundIconButton(
                      icon: Icons.add,
                      semanticLabel: l10n.a11yIncrease,
                      onPressed: () => add(item.step),
                    ),
                    if (isTime) ...[
                      const SizedBox(width: AppSpacing.statsControlGap),
                      Flexible(
                        child: GoalTimerButton(item: item, enabled: true),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
