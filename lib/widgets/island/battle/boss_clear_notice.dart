import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../state/app_state.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/art_assets.dart';
import '../../notice_card.dart';

/// Congratulation notice above the island after its boss is purified.
class BossClearNotice extends StatelessWidget {
  const BossClearNotice({super.key, required this.islandId});

  final String islandId;

  String _message(AppLocalizations l10n, String island) {
    switch (island) {
      case 'green':
        return l10n.battleGreenBossCleared;
      case 'volcano':
        return l10n.battleVolcanoBossCleared;
      case 'snow':
        return l10n.battleSnowBossCleared;
      default:
        return l10n.battleBeachBossCleared;
    }
  }

  @override
  Widget build(BuildContext context) {
    final island = ArtAssets.normalizeIslandId(islandId);
    final visible = context.watch<AppState>().isBossNoticeVisibleOn(island);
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
            title: _message(AppLocalizations.of(context), island),
          ),
        ),
      ),
    );
  }
}
