import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../glass_card.dart';
import '../task_pages/task_progress_bar.dart';
import 'goal_performance_view.dart';

/// Gauge row: item name, total / target unit, progress bar and achieved pill.
class GoalPerformanceGauge extends StatelessWidget {
  const GoalPerformanceGauge({super.key, required this.entry});

  final GoalPerformanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final item = entry.item;
    final achieved = entry.total >= entry.target;
    final progress = entry.target > 0 ? entry.total / entry.target : 0.0;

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
          const SizedBox(height: AppSpacing.statsCardRowGap),
          Text(
            '${entry.total} / ${entry.target} ${entry.unit}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.statsCardRowGap),
          TaskProgressBar(value: progress),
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
