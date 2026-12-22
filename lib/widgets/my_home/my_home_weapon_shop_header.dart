import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../safe_asset_image.dart';

/// Currency chip shown above the weapon shop panel.
class WeaponShopCurrencyChip extends StatelessWidget {
  const WeaponShopCurrencyChip({super.key, required this.lightPower});

  final int lightPower;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeWardrobeCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SafeAssetImage(
              assetPath: ArtAssets.iconSparkleGold,
              label: 'sparkle',
              width: AppSpacing.shopItemCardIconSize,
              height: AppSpacing.shopItemCardIconSize,
              filterQuality: FilterQuality.none,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                '$lightPower ${l10n.shopCurrency}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.myHomeWardrobeAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Current user level and a mini XP progress bar for the weapon shop header.
class WeaponShopLevelChip extends StatelessWidget {
  const WeaponShopLevelChip({
    super.key,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.progress,
  });

  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final barWidth =
        MediaQuery.sizeOf(context).width *
        AppSpacing.myHomeWeaponShopXpBarWidthFactor;
    return DecoratedBox(
      key: const ValueKey('my_home_weapon_shop_level'),
      decoration: BoxDecoration(
        color: AppColors.myHomeWardrobeCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                l10n.myHomeWeaponShopLevel(level),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.myHomeWardrobeAccent,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            SizedBox(
              width: barWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: AppSpacing.myHomeWeaponShopXpBarHeight,
                      backgroundColor: AppColors.myHomeWardrobePricePill,
                      color: AppColors.myHomeWeaponShopGreen,
                    ),
                  ),
                  Text(
                    '$xpIntoLevel/$xpForNextLevel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.shopItemCardPrice.copyWith(
                      color: AppColors.myHomeWardrobeMutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Striped awning with the weapon shop sign and close button.
class WeaponShopAwning extends StatelessWidget {
  const WeaponShopAwning({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: AppSpacing.myHomeWeaponShopAwningHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _AwningPainter())),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.myHomeWeaponShopSign,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.myHomeWeaponShopOchre),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  l10n.myHomeWeaponShopTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.shopTabSelected.copyWith(
                    color: AppColors.myHomeWardrobeAccent,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.xs,
            right: AppSpacing.xs,
            child: Tooltip(
              message: l10n.myHomeWeaponShopClose,
              child: GestureDetector(
                key: const ValueKey('my_home_weapon_shop_close'),
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.myHomeWeaponShopRed,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: AppSpacing.myHomeWardrobeCloseSize,
                    height: AppSpacing.myHomeWardrobeCloseSize,
                    child: Icon(
                      Icons.close,
                      color: AppColors.white,
                      size: AppSpacing.myHomeOverlayIconSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AwningPainter extends CustomPainter {
  const _AwningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripes = AppSpacing.myHomeWeaponShopAwningStripes;
    final stripeWidth = size.width / stripes;
    final scallop = AppSpacing.myHomeWeaponShopAwningScallop;
    final base = size.height - scallop;
    for (var i = 0; i < stripes; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? AppColors.myHomeWardrobeAccent
            : AppColors.myHomeWeaponShopOchre;
      final left = i * stripeWidth;
      final path = Path()
        ..moveTo(left, 0)
        ..lineTo(left + stripeWidth, 0)
        ..lineTo(left + stripeWidth, base)
        ..arcToPoint(
          Offset(left, base),
          radius: Radius.elliptical(stripeWidth / 2, scallop),
          clockwise: true,
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_AwningPainter oldDelegate) => false;
}

/// Small colored label used for badges.
class WeaponShopBadge extends StatelessWidget {
  const WeaponShopBadge({
    super.key,
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.shopItemCardPrice.copyWith(color: textColor),
        ),
      ),
    );
  }
}
