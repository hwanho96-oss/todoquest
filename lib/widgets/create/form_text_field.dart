import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Single-line rounded input on [BackgroundPalette.inputBg].
class FormTextField extends StatelessWidget {
  const FormTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.onEditingComplete,
    this.trailing,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hintText;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// When set, the keyboard action no longer unfocuses the field by default.
  final VoidCallback? onEditingComplete;

  /// Optional icon button shown inside the field on the right.
  final Widget? trailing;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final trailingWidget = trailing;

    return Container(
      height: AppSpacing.formFieldHeight,
      decoration: BoxDecoration(
        color: palette.inputBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.formFieldPaddingLeft,
        right: trailingWidget == null
            ? AppSpacing.formFieldPaddingLeft
            : AppSpacing.formFieldPaddingRight,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              maxLines: 1,
              textInputAction: textInputAction,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onSubmitted: onSubmitted,
              onEditingComplete: onEditingComplete,
              cursorColor: palette.textPrimary,
              style: AppTextStyles.formInput.copyWith(
                color: palette.textPrimary,
              ),
              decoration: InputDecoration.collapsed(
                hintText: hintText,
                hintStyle: AppTextStyles.formInput.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
          ),
          if (trailingWidget != null) ...[
            const SizedBox(width: AppSpacing.formRowGap),
            trailingWidget,
          ],
        ],
      ),
    );
  }
}
