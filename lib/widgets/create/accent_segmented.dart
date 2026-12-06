import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Equal-width option toggle on an [BackgroundPalette.inputBg] track.
/// The selected option uses [BackgroundPalette.accent].
class AccentSegmented<T> extends StatelessWidget {
  const AccentSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  }) : assert(options.length >= 2);

  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final radius = BorderRadius.circular(AppSpacing.radiusInput);

    return Container(
      height: AppSpacing.formFieldHeight,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(color: palette.inputBg, borderRadius: radius),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option == selected,
                child: Material(
                  color: option == selected
                      ? palette.accent
                      : AppColors.transparent,
                  borderRadius: radius,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(option),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Text(
                          labelOf(option),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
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
    );
  }
}
