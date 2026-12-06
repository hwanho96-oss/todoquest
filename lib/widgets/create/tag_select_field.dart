import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/task_tag.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'tag_labels.dart';

/// Dropdown-style field that picks one [TaskTag] from a bottom sheet.
///
/// Picking the already-selected tag clears the selection.
class TagSelectField extends StatelessWidget {
  const TagSelectField({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TaskTag? selected;
  final ValueChanged<TaskTag?> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final palette = context.read<AppState>().palette;
    final picked = await showModalBottomSheet<TaskTag>(
      context: context,
      useRootNavigator: true,
      backgroundColor: palette.screenBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheetTop),
        ),
      ),
      builder: (sheetContext) => _TagPickerSheet(selected: selected),
    );
    if (picked == null) return;
    onChanged(picked == selected ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final current = selected;

    return Material(
      color: palette.inputBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openPicker(context),
        child: SizedBox(
          height: AppSpacing.formDropdownHeight,
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.formFieldPaddingLeft,
              right: AppSpacing.formFieldPaddingRight,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.formTagFloatLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.formFloatLabel.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.formFloatLabelGap),
                      Text(
                        current == null
                            ? l10n.formTagHint
                            : tagLabel(l10n, current),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.formInput.copyWith(
                          color: current == null
                              ? palette.textSecondary
                              : palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.formRowGap),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: AppSpacing.formIconSize,
                  color: palette.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPickerSheet extends StatelessWidget {
  const _TagPickerSheet({required this.selected});

  final TaskTag? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                l10n.formTagFloatLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.formLabel.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            for (final tag in TaskTag.values)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Material(
                  color: tag == selected
                      ? palette.accent
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(tag),
                    child: SizedBox(
                      height: AppSpacing.formFieldHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.formFieldPaddingLeft,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tagLabel(l10n, tag),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tag == selected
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
