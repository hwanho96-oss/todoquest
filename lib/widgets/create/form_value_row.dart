import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Tappable label / value row (date, time). The whole row opens [onTap].
class FormValueRow extends StatelessWidget {
  const FormValueRow({
    super.key,
    required this.label,
    required this.value,
    required this.trailing,
    required this.onTap,
    this.isPlaceholder = false,
  });

  final String label;
  final String value;

  /// Icon (or small icon button) at the right edge.
  final Widget trailing;
  final VoidCallback onTap;

  /// Shows [value] in the secondary color when nothing is selected.
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final textStyle = AppTextStyles.formInput;

    return Material(
      color: palette.inputBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppSpacing.formFieldHeight,
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.formFieldPaddingLeft,
              right: AppSpacing.formFieldPaddingRight,
            ),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(color: palette.textSecondary),
                  ),
                ),
                const SizedBox(width: AppSpacing.formRowGap),
                Expanded(
                  flex: 2,
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: textStyle.copyWith(
                      color: isPlaceholder
                          ? palette.textSecondary
                          : palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.formRowGap),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
