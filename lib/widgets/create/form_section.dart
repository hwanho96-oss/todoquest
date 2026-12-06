import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../glass_card.dart';

/// Labeled glass card grouping related form inputs.
///
/// Includes the trailing [AppSpacing.formSectionGap] so sections can be
/// listed back to back.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.formSectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.formLabelGap),
          GlassCard(
            color: palette.groupBg,
            border: Border.all(color: AppColors.sheetStroke),
            padding: const EdgeInsets.all(AppSpacing.formCardPadding),
            child: child,
          ),
        ],
      ),
    );
  }
}
