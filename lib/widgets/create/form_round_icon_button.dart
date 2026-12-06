import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';

/// Circular [BackgroundPalette.inputBg] button with a centered icon
/// (form close, checklist add). Disabled when [onPressed] is null.
class FormRoundIconButton extends StatelessWidget {
  const FormRoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSpacing.formRoundButtonSize,
        child: Material(
          color: palette.inputBg,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Icon(
              icon,
              size: AppSpacing.formIconSize,
              color: enabled ? palette.textPrimary : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
