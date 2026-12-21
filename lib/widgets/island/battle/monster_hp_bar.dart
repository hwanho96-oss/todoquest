import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import 'beach_monster_spec.dart';

/// Monster name and a thin pixel HP bar split into one cell per HP.
class MonsterHpBar extends StatelessWidget {
  const MonsterHpBar({
    super.key,
    required this.spec,
    required this.hp,
    required this.maxHp,
    required this.scale,
  });

  final BeachMonsterSpec spec;
  final int hp;
  final int maxHp;
  final int scale;

  String _name(AppLocalizations l10n) {
    switch (spec.wave) {
      case 1:
        return l10n.battleMonkeySidekickName;
      case 2:
        return l10n.battleMonkeyBossName;
      default:
        return l10n.battleSkeletonName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = scale.toDouble();
    final nameStyle = AppTextStyles.goldPill.copyWith(
      color: spec.isBoss ? AppColors.goldHi : AppColors.white,
      shadows: const [Shadow(color: AppColors.inkPixel, offset: Offset(1, 1))],
    );
    final barWidth =
        maxHp * AppSpacing.monsterHpCellWidth +
        (maxHp - 1) * AppSpacing.monsterHpCellGap +
        AppSpacing.monsterHpBarBorder * 2;
    final barHeight =
        AppSpacing.monsterHpBarHeight + AppSpacing.monsterHpBarBorder * 2;

    return SizedBox(
      width: AppSpacing.monsterLabelWidth * s,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSpacing.monsterNameHeight * s,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (spec.isBoss) ...[
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.monsterHpCellGap * s,
                    ),
                    color: AppColors.inkPixel,
                    child: Text(
                      l10n.battleBossBadge,
                      maxLines: 1,
                      style: AppTextStyles.goldPill.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.monsterHpCellGap * 2 * s),
                ],
                Flexible(
                  child: Text(
                    _name(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: nameStyle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.monsterNameGap * s),
          Container(
            key: const ValueKey('monster-hp-bar'),
            width: barWidth * s,
            height: barHeight * s,
            padding: EdgeInsets.all(AppSpacing.monsterHpBarBorder * s),
            color: AppColors.inkPixel,
            child: Row(
              children: [
                for (var i = 0; i < maxHp; i++) ...[
                  if (i > 0) SizedBox(width: AppSpacing.monsterHpCellGap * s),
                  Expanded(
                    child: ColoredBox(
                      color: i < hp ? AppColors.gold : AppColors.cardTeal70,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
