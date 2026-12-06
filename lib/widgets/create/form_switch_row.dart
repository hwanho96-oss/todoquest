import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Text + [Switch] row (repeat). Track uses palette input / accent colors.
class FormSwitchRow extends StatelessWidget {
  const FormSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return SizedBox(
      height: AppSpacing.formSwitchRowHeight,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.formInput.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.formRowGap),
          Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            trackOutlineColor: const WidgetStatePropertyAll(
              AppColors.transparent,
            ),
            trackColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? palette.accent
                  : palette.inputBg,
            ),
            thumbColor: const WidgetStatePropertyAll(AppColors.white85),
          ),
        ],
      ),
    );
  }
}
