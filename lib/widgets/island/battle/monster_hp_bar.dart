import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';

/// Monster name and a thin pixel HP bar split into one cell per HP.
class MonsterHpBar extends StatelessWidget {
  const MonsterHpBar({
    super.key,
    required this.monsterId,
    required this.isBoss,
    required this.hp,
    required this.maxHp,
    required this.scale,
  });

  /// Id of the episode leader or the episode 5 boss.
  final String monsterId;
  final bool isBoss;
  final int hp;
  final int maxHp;
  final int scale;

  String _name(AppLocalizations l10n) {
    switch (monsterId) {
      case 'i1_bat':
        return l10n.monsterNameBat;
      case 'i1_goblin':
        return l10n.monsterNameGoblin;
      case 'i1_skeleton':
        return l10n.battleSkeletonName;
      case 'i1_spider':
        return l10n.monsterNameSpider;
      case 'monkey':
        return l10n.battleMonkeyBossName;
      case 'monkey_sidekick':
        return l10n.battleMonkeySidekickName;
      case 'i2_spirit':
        return l10n.monsterNameSpirit;
      case 'i2_sprout':
        return l10n.monsterNameSprout;
      case 'i2_golem':
        return l10n.monsterNameGolem;
      case 'i2_flower':
        return l10n.monsterNameFlower;
      case 'croc':
        return l10n.monsterNameCroc;
      case 'i3_ogre':
        return l10n.monsterNameOgre;
      case 'i3_firecat':
        return l10n.monsterNameFirecat;
      case 'i3_pumpkin':
        return l10n.monsterNamePumpkin;
      case 'i3_crystal':
        return l10n.monsterNameCrystal;
      case 'snake':
        return l10n.monsterNameSnake;
      case 'i4_iceimp':
        return l10n.monsterNameIceImp;
      case 'i4_wisp':
        return l10n.monsterNameWisp;
      case 'i4_icebear':
        return l10n.monsterNameIceBear;
      case 'i4_snowbeast':
        return l10n.monsterNameSnowBeast;
      case 'iceking':
        return l10n.monsterNameIceKing;
      default:
        return l10n.battleSkeletonName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = scale.toDouble();
    final nameStyle = AppTextStyles.goldPill.copyWith(
      color: isBoss ? AppColors.goldHi : AppColors.white,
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
                if (isBoss) ...[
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
          SizedBox(
            height: barHeight * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                key: const ValueKey('monster-hp-bar'),
                width: barWidth * s,
                height: barHeight * s,
                padding: EdgeInsets.all(AppSpacing.monsterHpBarBorder * s),
                color: AppColors.inkPixel,
                child: Row(
                  children: [
                    for (var i = 0; i < maxHp; i++) ...[
                      if (i > 0)
                        SizedBox(width: AppSpacing.monsterHpCellGap * s),
                      Expanded(
                        child: ColoredBox(
                          color: i < hp ? AppColors.gold : AppColors.cardTeal70,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
