import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../models/task_tag.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../create/tag_labels.dart';

/// Yellow calendar-header pill that opens the goal bundle picker.
class BundleSelectPill extends StatelessWidget {
  const BundleSelectPill({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return Semantics(
      button: true,
      child: SizedBox(
        height: AppSpacing.calendarPillHeight,
        child: Material(
          color: palette.accent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.calendarPillPaddingH,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  AppLocalizations.of(context).statsSelectBundle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.calendarPill.copyWith(
                    color: palette.accentText,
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

/// Bottom sheet listing [bundles]. Resolves to the tapped bundle, or null
/// when dismissed.
Future<GoalBundle?> showBundlePickerSheet({
  required BuildContext context,
  required List<GoalBundle> bundles,
  required String? selectedId,
}) {
  final palette = context.read<AppState>().palette;
  return showModalBottomSheet<GoalBundle>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: palette.screenBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusSheetTop),
      ),
    ),
    builder: (_) => _BundlePickerSheet(bundles: bundles, selectedId: selectedId),
  );
}

class _BundlePickerSheet extends StatelessWidget {
  const _BundlePickerSheet({required this.bundles, required this.selectedId});

  final List<GoalBundle> bundles;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                AppLocalizations.of(context).statsSelectBundle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.formLabel.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            for (final bundle in bundles)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: _BundleRow(
                  bundle: bundle,
                  selected: bundle.id == selectedId,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BundleRow extends StatelessWidget {
  const _BundleRow({required this.bundle, required this.selected});

  final GoalBundle bundle;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final tag = TaskTag.fromId(bundle.tagId);
    final textColor = selected ? palette.accentText : palette.textPrimary;
    final subColor = selected ? palette.accentText : palette.textSecondary;
    final sub = [
      l10n.statsItemCount(bundle.items.length),
      if (tag != null) tagLabel(l10n, tag),
    ].join(' · ');

    return Material(
      color: selected ? palette.accent : AppColors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(bundle),
        child: SizedBox(
          height: AppSpacing.statsBundleRowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.formFieldPaddingLeft,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bundle.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formLabel.copyWith(color: textColor),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(color: subColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
