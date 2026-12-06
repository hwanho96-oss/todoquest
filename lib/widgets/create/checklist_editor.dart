import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'form_round_icon_button.dart';
import 'form_text_field.dart';

/// Checklist input with an add button and the list of added items.
///
/// The parent owns [controller] and [items]; this widget only reports
/// [onAdd] / [onRemove].
class ChecklistEditor extends StatelessWidget {
  const ChecklistEditor({
    super.key,
    required this.controller,
    required this.items,
    required this.canAdd,
    required this.onAdd,
    required this.onRemove,
  });

  final TextEditingController controller;
  final List<String> items;

  /// False once the item limit is reached.
  final bool canAdd;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FormTextField(
                controller: controller,
                hintText: l10n.formChecklistHint,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onAdd(),
                // Keep the keyboard open so several items can be typed.
                onEditingComplete: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.formRowGap),
            FormRoundIconButton(
              icon: Icons.add,
              semanticLabel: l10n.a11yAddItem,
              onPressed: canAdd ? onAdd : null,
            ),
          ],
        ),
        if (items.isNotEmpty) const SizedBox(height: AppSpacing.formRowGap),
        for (var i = 0; i < items.length; i++)
          SizedBox(
            height: AppSpacing.formChecklistItemHeight,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.formFieldPaddingLeft,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      items[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.formInput.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => onRemove(i),
                    tooltip: l10n.a11yRemoveItem,
                    icon: const Icon(Icons.close),
                    iconSize: AppSpacing.formSmallIconSize,
                    color: palette.textSecondary,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
