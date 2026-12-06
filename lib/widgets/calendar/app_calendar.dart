import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../glass_card.dart';
import 'calendar_month_grid.dart';

/// Shared glass calendar card (Figma 349:895): month header, optional hint,
/// Monday-first date grid.
///
/// Only picks dates. Saving, cancelling or bundle selection belong to callers,
/// which can fill [headerTrailing] (e.g. a pill) and [hint].
class AppCalendar extends StatelessWidget {
  const AppCalendar({
    super.key,
    required this.focusedMonth,
    required this.onFocusedMonthChanged,
    required this.selectedDate,
    required this.onDateSelected,
    required this.firstDate,
    required this.lastDate,
    this.selectableDayPredicate,
    this.headerTrailing,
    this.hint,
  });

  /// Any day inside the month to show.
  final DateTime focusedMonth;
  final ValueChanged<DateTime> onFocusedMonthChanged;

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  final DateTime firstDate;
  final DateTime lastDate;

  /// Extra filter on top of the [firstDate]…[lastDate] range.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Top-right slot of the header row.
  final Widget? headerTrailing;

  /// Centered line under the header.
  final String? hint;

  bool _isSelectable(DateTime day) {
    final d = CalendarDates.dayOf(day);
    if (d.isBefore(CalendarDates.dayOf(firstDate))) return false;
    if (d.isAfter(CalendarDates.dayOf(lastDate))) return false;
    return selectableDayPredicate?.call(d) ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final palette = appState.palette;
    final month = CalendarDates.monthOf(focusedMonth);
    final hint = this.hint;

    return GlassCard(
      color: palette.groupBg,
      border: Border.all(color: AppColors.sheetStroke),
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      padding: const EdgeInsets.all(AppSpacing.calendarCardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CalendarHeader(
            month: month,
            canGoPrev: month.isAfter(CalendarDates.monthOf(firstDate)),
            canGoNext: month.isBefore(CalendarDates.monthOf(lastDate)),
            onMonthChanged: onFocusedMonthChanged,
            trailing: headerTrailing,
          ),
          if (hint != null) ...[
            const SizedBox(height: AppSpacing.calendarHintGap),
            Text(
              hint,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.calendarHint.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.calendarHintGap),
          CalendarMonthGrid(
            month: month,
            today: appState.dayClock.today(),
            selectedDate: selectedDate,
            isSelectable: _isSelectable,
            onDateSelected: onDateSelected,
          ),
        ],
      ),
    );
  }
}

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.month,
    required this.canGoPrev,
    required this.canGoNext,
    required this.onMonthChanged,
    required this.trailing,
  });

  final DateTime month;
  final bool canGoPrev;
  final bool canGoNext;
  final ValueChanged<DateTime> onMonthChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final l10n = AppLocalizations.of(context);
    final title = MaterialLocalizations.of(context).formatMonthYear(month);
    final trailing = this.trailing;

    return SizedBox(
      height: AppSpacing.calendarHeaderHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _NavButton(
                      icon: Icons.chevron_left,
                      semanticLabel: l10n.a11yPrevMonth,
                      onPressed: canGoPrev
                          ? () => onMonthChanged(
                              DateTime(month.year, month.month - 1),
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.calendarHeaderGap),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.calendarMonth.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.calendarHeaderGap),
                    _NavButton(
                      icon: Icons.chevron_right,
                      semanticLabel: l10n.a11yNextMonth,
                      onPressed: canGoNext
                          ? () => onMonthChanged(
                              DateTime(month.year, month.month + 1),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.calendarHeaderGap),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        constraints.maxWidth *
                        AppSpacing.calendarTrailingMaxWidthFactor,
                  ),
                  child: trailing,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Round [BackgroundPalette.inputBg] month arrow; dimmed when [onPressed] is null.
class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : AppSpacing.calendarNavDisabledOpacity,
        child: SizedBox.square(
          dimension: AppSpacing.calendarNavButtonSize,
          child: Material(
            color: palette.inputBg,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Icon(
                icon,
                size: AppSpacing.calendarNavIconSize,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
