import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../detail_popup.dart';
import '../safe_asset_image.dart';
import 'shop_item_name.dart';

/// Opens a transparent dialog with [ShopItemDetailPopup].
Future<void> showShopItemDetail(
  BuildContext context,
  ShopItem item, {
  int? overridePrice,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.detailPopupScreenMarginV,
        ),
        child: ShopItemDetailPopup(item: item, overridePrice: overridePrice),
      );
    },
  );
}

/// Maps a [ShopItem] onto the generic [DetailPopup] with live AppState.
class ShopItemDetailPopup extends StatefulWidget {
  const ShopItemDetailPopup({
    super.key,
    required this.item,
    this.overridePrice,
  });

  final ShopItem item;

  /// Discounted price charged instead of [ShopItem.price], when set.
  final int? overridePrice;

  @override
  State<ShopItemDetailPopup> createState() => _ShopItemDetailPopupState();
}

class _ShopItemDetailPopupState extends State<ShopItemDetailPopup> {
  bool _busy = false;
  String? _message;

  void _close() => Navigator.of(context).pop();

  String _categoryLabel(AppLocalizations l10n, ShopCategory category) {
    return switch (category) {
      ShopCategory.top => l10n.shopTabTop,
      ShopCategory.bottom => l10n.shopTabBottom,
      ShopCategory.weapon => l10n.shopTabWeapon,
    };
  }

  Future<void> _onAction({required bool owned, required bool equipped}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });

    final appState = context.read<AppState>();
    final item = widget.item;
    final l10n = AppLocalizations.of(context);

    try {
      if (!owned) {
        final result = await appState.buyItem(
          item.id,
          overridePrice: widget.overridePrice,
        );
        if (!mounted) return;
        if (result == ShopBuyResult.notEnoughLight) {
          setState(() => _message = l10n.shopNotEnoughLight);
        } else if (result == ShopBuyResult.levelLocked) {
          setState(
            () => _message = l10n.myHomeWeaponShopLocked(item.requiredLevel),
          );
        }
      } else if (equipped) {
        await appState.unequip(item.category);
      } else {
        await appState.equipItem(item.id);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _art(ShopItem item) {
    final path = item.imagePath;
    if (path != null) {
      return SafeAssetImage(
        assetPath: path,
        label: item.nameKey,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.none,
      );
    }
    return const ColoredBox(
      color: AppColors.white12,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: AppColors.white40,
          size: AppSpacing.detailPopupArtPlaceholderIconSize,
        ),
      ),
    );
  }

  Widget _buyLeading(int price) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SafeAssetImage(
          assetPath: ArtAssets.iconSparkleGold,
          label: 'sparkle',
          width: AppSpacing.detailPopupActionIconSize,
          height: AppSpacing.detailPopupActionIconSize,
          filterQuality: FilterQuality.none,
        ),
        const SizedBox(width: AppSpacing.detailPopupActionIconGap),
        Text(
          '$price',
          style: AppTextStyles.detailPopupAction.copyWith(
            color: AppColors.textOnGold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final item = widget.item;
    final owned = appState.isOwned(item.id);
    final equippedId = appState.equippedId(item.category);
    final equipped = equippedId == item.id;

    final String actionLabel;
    final bool actionSecondary;
    final Widget? actionLeading;
    if (!owned) {
      actionLabel = l10n.shopBuy;
      actionSecondary = false;
      actionLeading = _buyLeading(widget.overridePrice ?? item.price);
    } else if (equipped) {
      actionLabel = l10n.shopUnequip;
      actionSecondary = true;
      actionLeading = null;
    } else {
      actionLabel = l10n.shopEquip;
      actionSecondary = false;
      actionLeading = null;
    }

    final String? statusLabel;
    if (equipped) {
      statusLabel = l10n.shopBadgeEquipped;
    } else if (owned) {
      statusLabel = l10n.shopBadgeOwned;
    } else {
      statusLabel = null;
    }

    return DetailPopup(
      title: l10n.shopDetailTitle,
      onClose: _close,
      onBack: _close,
      backTooltip: l10n.shopPopupBack,
      closeTooltip: l10n.shopPopupClose,
      art: _art(item),
      statusLabel: statusLabel,
      name: shopItemName(l10n, item.nameKey),
      rows: [
        DetailInfoRow(
          label: l10n.shopInfoCategory,
          value: _categoryLabel(l10n, item.category),
        ),
        DetailInfoRow(
          label: l10n.shopInfoPrice,
          value: '${widget.overridePrice ?? item.price}',
          valueLeading: const SafeAssetImage(
            assetPath: ArtAssets.iconSparkleGold,
            label: 'sparkle',
            width: AppSpacing.detailPopupInfoIconSize,
            height: AppSpacing.detailPopupInfoIconSize,
            filterQuality: FilterQuality.none,
          ),
        ),
      ],
      actionLabel: actionLabel,
      actionLeading: actionLeading,
      actionSecondary: actionSecondary,
      message: _message,
      onAction: () => _onAction(owned: owned, equipped: equipped),
    );
  }
}
