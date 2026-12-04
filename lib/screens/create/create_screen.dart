import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_text_styles.dart';

/// Create flow — pushed above the tab shell via `/create`.
class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;

    return Scaffold(
      backgroundColor: palette.screenBg,
      appBar: AppBar(
        backgroundColor: palette.screenBg,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        title: Text(
          l10n.appName,
          style: AppTextStyles.title.copyWith(color: palette.textPrimary),
        ),
      ),
      body: Center(
        child: Text(
          l10n.appName,
          style: AppTextStyles.body.copyWith(color: palette.textSecondary),
        ),
      ),
    );
  }
}
