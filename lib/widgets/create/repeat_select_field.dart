import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/task_repeat.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'form_value_row.dart';
import 'option_picker_sheet.dart';

/// Localized option label for [kind].
String repeatLabel(AppLocalizations l10n, TaskRepeatKind kind) {
  return switch (kind) {
    TaskRepeatKind.none => l10n.formRepeatOff,
    TaskRepeatKind.daily => l10n.formRepeatDaily,
    TaskRepeatKind.weekly => l10n.formRepeatWeekly,
    TaskRepeatKind.monthly => l10n.formRepeatMonthly,
    TaskRepeatKind.yearly => l10n.formRepeatYearly,
  };
}

/// Rule hint anchored on [date] ("매주 일요일"), or null when not needed.
String? repeatRuleHint(
  AppLocalizations l10n,
  TaskRepeatKind kind,
  DateTime date,
) {
  return switch (kind) {
    TaskRepeatKind.none || TaskRepeatKind.daily => null,
    TaskRepeatKind.weekly => l10n.repeatWeeklyOn(
      DateFormat.EEEE(l10n.localeName).format(date),
    ),
    TaskRepeatKind.monthly => l10n.repeatMonthlyOn(date.day),
    TaskRepeatKind.yearly => l10n.repeatYearlyOn(date.month, date.day),
  };
}

/// "Repeat" row that opens a 5-option sheet, with a rule hint below.
class RepeatSelectField extends StatelessWidget {
  const RepeatSelectField({
    super.key,
    required this.kind,
    required this.date,
    required this.onChanged,
  });

  final TaskRepeatKind kind;

  /// Start date; the hint follows its weekday / day.
  final DateTime date;
  final ValueChanged<TaskRepeatKind> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionPickerSheet<TaskRepeatKind>(
      context: context,
      title: l10n.formRepeatLabel,
      options: TaskRepeatKind.values,
      selected: kind,
      labelOf: (option) => repeatLabel(l10n, option),
    );
    if (picked == null || picked == kind) return;
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final hint = repeatRuleHint(l10n, kind, date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormValueRow(
          label: l10n.formRepeatLabel,
          value: repeatLabel(l10n, kind),
          isPlaceholder: kind == TaskRepeatKind.none,
          onTap: () => _openPicker(context),
          trailing: Icon(
            Icons.keyboard_arrow_down,
            size: AppSpacing.formIconSize,
            color: palette.textPrimary,
          ),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.formHintGap,
              left: AppSpacing.formFieldPaddingLeft,
              right: AppSpacing.formFieldPaddingRight,
            ),
            child: Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.formFloatLabel.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
