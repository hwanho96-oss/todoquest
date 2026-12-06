import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Full-width form submit button. Disabled (and inert) when [onPressed] is null.
class FormPrimaryButton extends StatelessWidget {
  const FormPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      child: SizedBox(
        height: AppSpacing.formButtonHeight,
        child: Material(
          color: enabled ? palette.accent : palette.buttonDisabledBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formButton.copyWith(
                    color: enabled
                        ? palette.accentText
                        : palette.buttonDisabledText,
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
