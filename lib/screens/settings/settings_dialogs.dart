import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'settings_section.dart';

/// Label for [code] in the language picker; null is the system default.
String settingsLanguageLabel(AppLocalizations l10n, String? code) {
  return switch (code) {
    'ko' => l10n.settingsLanguageKorean,
    'en' => l10n.settingsLanguageEnglish,
    'ja' => l10n.settingsLanguageJapanese,
    'zh' => l10n.settingsLanguageChinese,
    _ => l10n.settingsLanguageSystem,
  };
}

AlertDialog _dialog({
  required BuildContext context,
  required String title,
  required Widget content,
  required List<Widget> actions,
}) {
  final palette = context.read<AppState>().palette;
  return AlertDialog(
    backgroundColor: palette.screenBg,
    surfaceTintColor: palette.screenBg,
    title: Text(
      title,
      style: AppTextStyles.title.copyWith(color: palette.textPrimary),
    ),
    content: content,
    actions: actions,
  );
}

TextButton _action(
  BuildContext context,
  String label,
  VoidCallback onPressed, {
  bool danger = false,
}) {
  final palette = context.read<AppState>().palette;
  return TextButton(
    onPressed: onPressed,
    child: Text(
      label,
      style: AppTextStyles.formInput.copyWith(
        color: danger ? settingsDangerColor() : palette.textPrimary,
      ),
    ),
  );
}

/// Language choice dialog. Applies the selection immediately.
Future<void> showLanguageDialog(BuildContext context) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context);
  const options = <String?>[null, 'ko', 'en', 'ja', 'zh'];
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final palette = dialogContext.watch<AppState>().palette;
      return _dialog(
        context: dialogContext,
        title: l10n.settingsLanguage,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  settingsLanguageLabel(l10n, code),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.formInput.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                trailing: state.localeCode == code
                    ? Icon(Icons.check, color: palette.accent)
                    : null,
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  state.setLocaleCode(code);
                },
              ),
          ],
        ),
        actions: [
          _action(
            dialogContext,
            l10n.settingsCancel,
            () => Navigator.of(dialogContext).pop(),
          ),
        ],
      );
    },
  );
}

/// Island name input. An empty value restores the default name.
Future<void> showIslandNameDialog(BuildContext context) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context);
  final saved = await showDialog<String>(
    context: context,
    builder: (dialogContext) => _IslandNameDialog(
      initialName: state.islandName ?? '',
      l10n: l10n,
    ),
  );
  if (saved != null) await state.setIslandName(saved);
}

class _IslandNameDialog extends StatefulWidget {
  const _IslandNameDialog({required this.initialName, required this.l10n});

  final String initialName;
  final AppLocalizations l10n;

  @override
  State<_IslandNameDialog> createState() => _IslandNameDialogState();
}

class _IslandNameDialogState extends State<_IslandNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final palette = context.watch<AppState>().palette;
    return _dialog(
      context: context,
      title: l10n.settingsIslandName,
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: AppSpacing.settingsIslandNameMaxLength,
        style: AppTextStyles.formInput.copyWith(color: palette.textPrimary),
        decoration: InputDecoration(
          hintText: l10n.defaultIslandName,
          hintStyle: AppTextStyles.formInput.copyWith(
            color: palette.textSecondary,
          ),
          filled: true,
          fillColor: palette.inputBg,
          counterStyle: AppTextStyles.label.copyWith(
            color: palette.textSecondary,
          ),
        ),
      ),
      actions: [
        _action(
          context,
          l10n.settingsCancel,
          () => Navigator.of(context).pop(),
        ),
        _action(
          context,
          l10n.settingsSave,
          () => Navigator.of(context).pop(_controller.text),
        ),
      ],
    );
  }
}

/// Two confirmation steps. Returns true only when both are confirmed.
Future<bool> confirmResetAllData(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final first = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => _dialog(
      context: dialogContext,
      title: l10n.settingsResetAll,
      content: Text(
        l10n.settingsResetFirstMessage,
        style: AppTextStyles.body.copyWith(
          color: dialogContext.read<AppState>().palette.textPrimary,
        ),
      ),
      actions: [
        _action(
          dialogContext,
          l10n.settingsCancel,
          () => Navigator.of(dialogContext).pop(false),
        ),
        _action(
          dialogContext,
          l10n.settingsResetContinue,
          () => Navigator.of(dialogContext).pop(true),
          danger: true,
        ),
      ],
    ),
  );
  if (first != true || !context.mounted) return false;
  final second = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => _dialog(
      context: dialogContext,
      title: l10n.settingsResetAll,
      content: Text(
        l10n.settingsResetWarningMessage,
        style: AppTextStyles.body.copyWith(
          color: dialogContext.read<AppState>().palette.textPrimary,
        ),
      ),
      actions: [
        _action(
          dialogContext,
          l10n.settingsCancel,
          () => Navigator.of(dialogContext).pop(false),
        ),
        _action(
          dialogContext,
          l10n.settingsResetConfirm,
          () => Navigator.of(dialogContext).pop(true),
          danger: true,
        ),
      ],
    ),
  );
  return second == true;
}

/// In-app privacy notice.
Future<void> showPrivacyDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _dialog(
      context: dialogContext,
      title: l10n.settingsPrivacyPolicy,
      content: SingleChildScrollView(
        child: Text(
          l10n.settingsPrivacyBody,
          style: AppTextStyles.body.copyWith(
            color: dialogContext.read<AppState>().palette.textPrimary,
          ),
        ),
      ),
      actions: [
        _action(
          dialogContext,
          l10n.settingsClose,
          () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );
}
