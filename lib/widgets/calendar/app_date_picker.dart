import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'app_calendar.dart';
import 'calendar_month_grid.dart';

/// Centered calendar overlay. Returns the picked day on "save", or `null`
/// when the dim backdrop is tapped.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showGeneralDialog<DateTime>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.islandSelectDim,
    transitionDuration: AppDurations.appDatePickerDuration,
    pageBuilder: (context, animation, secondaryAnimation) =>
        _AppDatePickerDialog(
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
        ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppDurations.appDatePickerCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppSpacing.appDatePickerStartScale,
            end: 1,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AppDatePickerDialog extends StatefulWidget {
  const _AppDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_AppDatePickerDialog> createState() => _AppDatePickerDialogState();
}

class _AppDatePickerDialogState extends State<_AppDatePickerDialog> {
  late DateTime _selected;
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    final first = CalendarDates.dayOf(widget.firstDate);
    final last = CalendarDates.dayOf(widget.lastDate);
    var initial = CalendarDates.dayOf(widget.initialDate);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    _selected = initial;
    _focusedMonth = CalendarDates.monthOf(initial);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth * AppSpacing.calendarSideFactor;
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: Material(
              type: MaterialType.transparency,
              child: AppCalendar(
                focusedMonth: _focusedMonth,
                onFocusedMonthChanged: (month) =>
                    setState(() => _focusedMonth = month),
                selectedDate: _selected,
                onDateSelected: (day) => setState(() => _selected = day),
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                hint: l10n.calendarPickDateHint,
                headerTrailing: _SavePill(
                  label: l10n.calendarSave,
                  onPressed: () => Navigator.of(context).pop(_selected),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small [BackgroundPalette.accent] pill in the calendar header.
class _SavePill extends StatelessWidget {
  const _SavePill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return Semantics(
      button: true,
      child: SizedBox(
        height: AppSpacing.calendarPillHeight,
        child: Material(
          color: palette.accent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.calendarPillPaddingH,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
