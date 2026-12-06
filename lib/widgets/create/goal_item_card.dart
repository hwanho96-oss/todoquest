import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../models/goal_bundle.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'accent_segmented.dart';
import 'form_section.dart';
import 'form_text_field.dart';

/// Editable state of one goal item card. The form owns and disposes it.
class GoalItemFields {
  GoalItemFields(this.id);

  final String id;

  /// Lets the form scroll a freshly added card into view.
  final GlobalKey scrollKey = GlobalKey();
  final TextEditingController name = TextEditingController();
  final TextEditingController target = TextEditingController();
  final TextEditingController unit = TextEditingController();
  final TextEditingController step = TextEditingController();
  GoalPeriod period = GoalPeriod.week;

  List<Listenable> get listenables => [name, target, unit, step];

  GoalItem toItem(GoalKind kind) => GoalItem(
    id: id,
    name: name.text.trim(),
    period: period,
    target: int.tryParse(target.text) ?? 0,
    unit: kind == GoalKind.time ? '' : unit.text.trim(),
    step: int.tryParse(step.text) ?? 0,
  );

  void dispose() {
    name.dispose();
    target.dispose();
    unit.dispose();
    step.dispose();
  }
}

/// "Item {n}" card: name, period, target (+ unit) and step per tap.
class GoalItemCard extends StatelessWidget {
  const GoalItemCard({
    super.key,
    required this.number,
    required this.fields,
    required this.kind,
    required this.onPeriodChanged,
    this.onRemove,
  });

  /// 1-based position shown in the section label.
  final int number;
  final GoalItemFields fields;
  final GoalKind kind;
  final ValueChanged<GoalPeriod> onPeriodChanged;

  /// Null hides the remove button (last remaining item).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final isTime = kind == GoalKind.time;
    final remove = onRemove;

    final target = _LabeledField(
      label: fields.period == GoalPeriod.week
          ? l10n.bundleWeekTargetLabel
          : l10n.bundleMonthTargetLabel,
      child: _NumberField(
        controller: fields.target,
        hintText: l10n.bundleTargetHint,
        showMinutes: isTime,
      ),
    );

    return FormSection(
      label: l10n.bundleItemLabel(number),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LabeledField(
            label: l10n.bundleItemNameLabel,
            trailing: remove == null
                ? null
                : IconButton(
                    onPressed: remove,
                    tooltip: l10n.a11yRemoveItem,
                    icon: const Icon(Icons.close),
                    iconSize: AppSpacing.formSmallIconSize,
                    color: palette.textPrimary,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
            child: FormTextField(
              controller: fields.name,
              hintText: l10n.bundleItemNameHint,
              textInputAction: TextInputAction.next,
            ),
          ),
          const SizedBox(height: AppSpacing.formRowGap),
          _LabeledField(
            label: l10n.bundlePeriodLabel,
            child: AccentSegmented<GoalPeriod>(
              options: GoalPeriod.values,
              selected: fields.period,
              labelOf: (period) => period == GoalPeriod.week
                  ? l10n.bundlePeriodWeek
                  : l10n.bundlePeriodMonth,
              onChanged: onPeriodChanged,
            ),
          ),
          const SizedBox(height: AppSpacing.formRowGap),
          if (isTime)
            target
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: AppSpacing.formTargetFlex, child: target),
                const SizedBox(width: AppSpacing.formRowGap),
                Expanded(
                  flex: AppSpacing.formUnitFlex,
                  child: _LabeledField(
                    label: l10n.bundleUnitLabel,
                    child: FormTextField(
                      controller: fields.unit,
                      hintText: l10n.bundleUnitHint,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.formRowGap),
          _LabeledField(
            label: l10n.bundleStepLabel,
            child: _NumberField(
              controller: fields.step,
              hintText: l10n.bundleStepHint,
              showMinutes: isTime,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small in-card label above a field, with an optional trailing action.
class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.trailing,
  });

  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final trailingWidget = trailing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.formFloatLabel.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            ?trailingWidget,
          ],
        ),
        const SizedBox(height: AppSpacing.formSubLabelGap),
        child,
      ],
    );
  }
}

/// Digits-only field; time goals show a minutes suffix.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.hintText,
    required this.showMinutes,
  });

  final TextEditingController controller;
  final String hintText;
  final bool showMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;

    return FormTextField(
      controller: controller,
      hintText: hintText,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(AppRules.maxGoalDigits),
      ],
      trailing: showMinutes
          ? Text(
              l10n.bundleMinutes,
              maxLines: 1,
              style: AppTextStyles.formInput.copyWith(
                color: palette.textSecondary,
              ),
            )
          : null,
    );
  }
}
