import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/background_palette.dart';

/// Section label followed by a rounded card that groups settings rows.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(
            height: AppSpacing.settingsDividerHeight,
            thickness: AppSpacing.settingsDividerHeight,
            color: palette.fieldBorder,
          ),
        );
      }
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.formLabelGap,
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.formLabel.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ),
        Material(
          color: palette.groupBg,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: BorderSide(color: palette.fieldBorder),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }
}

/// One tappable or informational row inside a [SettingsSection].
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.showChevron = false,
  });

  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final titleColor = danger ? _dangerColor : palette.textPrimary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.settingsRowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.settingsRowPaddingH,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formInput.copyWith(color: titleColor),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  flex: 2,
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.formInput.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
              ?trailing,
              if (showChevron)
                Icon(
                  Icons.chevron_right,
                  size: AppSpacing.settingsIconSize,
                  color: palette.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red used for destructive settings actions.
const Color _dangerColor = AppColors.myHomeWeaponShopRed;

/// Switch styled with the current background palette.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final BackgroundPalette palette = context.watch<AppState>().palette;
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: palette.accentText,
      activeTrackColor: palette.accent,
      inactiveThumbColor: palette.textSecondary,
      inactiveTrackColor: palette.inputBg,
    );
  }
}

Color settingsDangerColor() => _dangerColor;
