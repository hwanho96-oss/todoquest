import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// A known Monday; `+ (weekday - 1)` days gives that weekday's date.
final DateTime _referenceMonday = DateTime(2024, 1, 1);

/// Short localized weekday name for [weekday] (1=Mon … 7=Sun).
String weekdayShortLabel(AppLocalizations l10n, int weekday) {
  final date = _referenceMonday.add(Duration(days: weekday - 1));
  return DateFormat.E(l10n.localeName).format(date);
}

/// Mon–Sun toggle chips for weekly repeat. At least one stays selected.
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// Selected [DateTime.weekday] values.
  final List<int> selected;
  final ValueChanged<List<int>> onChanged;

  void _toggle(int weekday) {
    final next = selected.toSet();
    if (next.contains(weekday)) {
      if (next.length == 1) return;
      next.remove(weekday);
    } else {
      next.add(weekday);
    }
    onChanged(next.toList()..sort());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final radius = BorderRadius.circular(AppSpacing.radiusInput);

    return Row(
      children: [
        for (var weekday = 1; weekday <= 7; weekday++) ...[
          if (weekday > 1) const SizedBox(width: AppSpacing.formWeekdayChipGap),
          Expanded(
            child: Semantics(
              button: true,
              selected: selected.contains(weekday),
              child: Material(
                color: selected.contains(weekday)
                    ? palette.accent
                    : palette.inputBg,
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _toggle(weekday),
                  child: SizedBox(
                    height: AppSpacing.formWeekdayChipHeight,
                    child: Center(
                      child: Text(
                        weekdayShortLabel(l10n, weekday),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: selected.contains(weekday)
                            ? AppTextStyles.formLabel.copyWith(
                                color: palette.accentText,
                              )
                            : AppTextStyles.formInput.copyWith(
                                color: palette.textSecondary,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
