import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../state/app_state.dart';
import '../../../theme/app_spacing.dart';
import '../../notice_card.dart';

/// Congratulation notice above the beach island after the boss is purified.
class BossClearNotice extends StatelessWidget {
  const BossClearNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final visible = context.watch<AppState>().bossNoticeVisible;
    if (!visible) return const SizedBox.shrink();
    return Positioned(
      key: const ValueKey('boss-clear-notice'),
      top: AppSpacing.bossNoticeTop,
      left: 0,
      right: 0,
      height: AppSpacing.bossNoticeHeight,
      child: Center(
        child: FractionallySizedBox(
          widthFactor: AppSpacing.bossNoticeWidthFactor,
          heightFactor: 1,
          child: NoticeCard(
            title: AppLocalizations.of(context).battleBeachBossCleared,
          ),
        ),
      ),
    );
  }
}
