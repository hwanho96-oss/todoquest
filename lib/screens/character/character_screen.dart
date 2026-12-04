import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_text_styles.dart';

/// Character tab placeholder — UI will be added later.
class CharacterScreen extends StatelessWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;

    return ColoredBox(
      color: palette.screenBg,
      child: Center(
        child: Text(
          l10n.tabCharacter,
          style: AppTextStyles.title.copyWith(color: palette.textPrimary),
        ),
      ),
    );
  }
}
