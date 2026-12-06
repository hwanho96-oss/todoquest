import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Date-only helpers shared by the calendar widgets.
abstract final class CalendarDates {
  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

  static bool isSameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  static int daysInMonth(DateTime month) =>
      DateUtils.getDaysInMonth(month.year, month.month);
}

/// Monday-first weekday row and date grid for one month.
///
/// Cells outside [month] stay empty. Non-selectable days are dimmed and inert.
class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.selectedDate,
    required this.isSelectable,
    required this.onDateSelected,
  });

  final DateTime month;
  final DateTime today;
  final DateTime? selectedDate;
  final bool Function(DateTime day) isSelectable;
  final ValueChanged<DateTime> onDateSelected;

  static const int _daysPerWeek = 7;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final localizations = MaterialLocalizations.of(context);
    final narrow = localizations.narrowWeekdays;
    // narrowWeekdays starts on Sunday; rotate to Monday first.
    final weekdays = [...narrow.sublist(1), narrow.first];

    final leading = DateTime(month.year, month.month).weekday - 1;
    final dayCount = CalendarDates.daysInMonth(month);
    final weekCount = ((leading + dayCount) / _daysPerWeek).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSpacing.calendarWeekdayHeight,
          child: ExcludeSemantics(
            child: Row(
              children: [
                for (final label in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.calendarWeekday.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.calendarWeekdayGap),
        for (var week = 0; week < weekCount; week++)
          SizedBox(
            height: AppSpacing.calendarDayRowHeight,
            child: Row(
              children: [
                for (var col = 0; col < _daysPerWeek; col++)
                  Expanded(
                    child: _cellAt(
                      week * _daysPerWeek + col - leading + 1,
                      dayCount,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cellAt(int dayNumber, int dayCount) {
    if (dayNumber < 1 || dayNumber > dayCount) return const SizedBox.shrink();
    final day = DateTime(month.year, month.month, dayNumber);
    return _DayCell(
      day: day,
      isToday: CalendarDates.isSameDay(day, today),
      isSelected: CalendarDates.isSameDay(day, selectedDate),
      isEnabled: isSelectable(day),
      onTap: () => onDateSelected(day),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final highlighted = isToday || isSelected;
    final Color textColor;
    if (highlighted) {
      textColor = palette.accentText;
    } else if (isEnabled) {
      textColor = palette.textPrimary;
    } else {
      textColor = palette.textSecondary;
    }

    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: isSelected,
      label: MaterialLocalizations.of(context).formatFullDate(day),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isEnabled ? onTap : null,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.calendarDayCircleSize,
              maxHeight: AppSpacing.calendarDayCircleSize,
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: highlighted
                    ? BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      )
                    : const BoxDecoration(),
                child: Center(
                  child: Text(
                    '${day.day}',
                    maxLines: 1,
                    style: AppTextStyles.calendarDay.copyWith(
                      color: textColor,
                      fontWeight: highlighted ? FontWeight.w700 : null,
                    ),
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
