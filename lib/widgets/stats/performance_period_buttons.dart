import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Weekly and monthly performance buttons placed side by side.
///
/// Both use the yellow pill fill; the selected one gets a border.
class PerformancePeriodButtons extends StatelessWidget {
  const PerformancePeriodButtons({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final GoalPeriod? selected;
  final ValueChanged<GoalPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: _PerformancePill(
            label: l10n.statsWeeklyPerformance,
            selected: selected == GoalPeriod.week,
            onPressed: () => onSelected(GoalPeriod.week),
          ),
        ),
        const SizedBox(width: AppSpacing.statsPerformanceButtonGap),
        Expanded(
          child: _PerformancePill(
            label: l10n.statsMonthlyPerformance,
            selected: selected == GoalPeriod.month,
            onPressed: () => onSelected(GoalPeriod.month),
          ),
        ),
      ],
    );
  }
}

class _PerformancePill extends StatelessWidget {
  const _PerformancePill({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        height: AppSpacing.calendarPillHeight,
        child: Material(
          color: palette.accent,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? palette.accentText : AppColors.transparent,
              width: AppSpacing.statsPerformanceSelectedBorderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.calendarPillPaddingH,
              ),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.calendarPill.copyWith(
                    color: palette.accentText,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
