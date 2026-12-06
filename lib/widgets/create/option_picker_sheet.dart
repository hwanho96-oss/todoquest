import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Bottom sheet that picks one of [options] (same look as the tag picker).
///
/// Resolves to the tapped option, or null when dismissed.
Future<T?> showOptionPickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<T> options,
  required T? selected,
  required String Function(T option) labelOf,
}) {
  final palette = context.read<AppState>().palette;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    backgroundColor: palette.screenBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheetTop),
      ),
    ),
    builder: (_) => _OptionPickerSheet<T>(
      title: title,
      options: options,
      selected: selected,
      labelOf: labelOf,
    ),
  );
}

class _OptionPickerSheet<T> extends StatelessWidget {
  const _OptionPickerSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<T> options;
  final T? selected;
  final String Function(T option) labelOf;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.formLabel.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Material(
                  color: option == selected
                      ? palette.accent
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(option),
                    child: SizedBox(
                      height: AppSpacing.formFieldHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.formFieldPaddingLeft,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            labelOf(option),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: option == selected
                                ? AppTextStyles.formLabel.copyWith(
                                    color: palette.accentText,
                                  )
                                : AppTextStyles.formInput.copyWith(
                                    color: palette.textPrimary,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
