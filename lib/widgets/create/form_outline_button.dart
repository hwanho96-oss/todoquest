import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Glass-outlined secondary form button (e.g. "+ Add item").
class FormOutlineButton extends StatelessWidget {
  const FormOutlineButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final radius = BorderRadius.circular(AppSpacing.radiusCard);

    return Semantics(
      button: true,
      child: SizedBox(
        height: AppSpacing.formAddItemHeight,
        child: Material(
          color: palette.groupBg,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(
              color: AppColors.tabBarStroke,
              width: AppSpacing.formAddItemBorderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: AppSpacing.formIconSize,
                    color: palette.textPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.formButton.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
