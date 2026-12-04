import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Character name + level pill drawn over the home island scene.
class NameTag extends StatelessWidget {
  const NameTag({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.nameTag,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.nameTagPaddingLeft,
          AppSpacing.nameTagPaddingTop,
          AppSpacing.nameTagPaddingRight,
          AppSpacing.nameTagPaddingBottom,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: AppTextStyles.nameTag.copyWith(color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}