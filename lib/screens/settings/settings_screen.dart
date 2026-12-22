import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'settings_dialogs.dart';
import 'settings_section.dart';

/// Settings screen: language, island name, reminder, sound, data reset, info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickReminderTime(BuildContext context, AppState state) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.reminderHour,
        minute: state.reminderMinute,
      ),
    );
    if (picked == null) return;
    await state.setReminderTime(picked.hour, picked.minute);
  }

  Future<void> _reset(BuildContext context, AppState state) async {
    final confirmed = await confirmResetAllData(context);
    if (!confirmed || !context.mounted) return;
    final message = AppLocalizations.of(context).settingsResetDone;
    await state.resetAllData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final palette = state.palette;
    final width = MediaQuery.sizeOf(context).width;
    final side = width * AppSpacing.settingsSideFactor;
    final reminderTime = TimeOfDay(
      hour: state.reminderHour,
      minute: state.reminderMinute,
    ).format(context);
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: palette.screenBg,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            side,
            AppSpacing.md,
            side,
            AppSpacing.settingsBottomPadding,
          ),
          children: [
            Row(
              children: [
                if (canPop)
                  IconButton(
                    tooltip: l10n.settingsBack,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back,
                      size: AppSpacing.settingsIconSize,
                      color: palette.textPrimary,
                    ),
                  ),
                Expanded(
                  child: Text(
                    l10n.tabSettings,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.formTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsSectionGeneral,
              children: [
                SettingsRow(
                  title: l10n.settingsLanguage,
                  value: settingsLanguageLabel(l10n, state.localeCode),
                  showChevron: true,
                  onTap: () => showLanguageDialog(context),
                ),
                SettingsRow(
                  title: l10n.settingsIslandName,
                  value: state.islandName ?? l10n.defaultIslandName,
                  showChevron: true,
                  onTap: () => showIslandNameDialog(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsSectionNotifications,
              children: [
                SettingsRow(
                  title: l10n.settingsDailyReminder,
                  trailing: SettingsSwitch(
                    value: state.reminderEnabled,
                    onChanged: state.setReminderEnabled,
                  ),
                ),
                if (state.reminderEnabled)
                  SettingsRow(
                    title: l10n.settingsReminderTime,
                    value: reminderTime,
                    showChevron: true,
                    onTap: () => _pickReminderTime(context, state),
                  ),
                SettingsRow(
                  title: l10n.settingsSoundEffects,
                  trailing: SettingsSwitch(
                    value: state.sfxEnabled,
                    onChanged: state.setSfxEnabled,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsSectionData,
              children: [
                SettingsRow(
                  title: l10n.settingsResetAll,
                  danger: true,
                  onTap: () => _reset(context, state),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              title: l10n.settingsSectionAbout,
              children: [
                SettingsRow(
                  title: l10n.settingsAppDisplayName,
                  value: l10n.settingsVersion,
                ),
                SettingsRow(
                  title: l10n.settingsPrivacyPolicy,
                  showChevron: true,
                  onTap: () => showPrivacyDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
