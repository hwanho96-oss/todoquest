import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/shop_category.dart';
import '../../state/app_state.dart';
import '../../state/shop_catalog.dart';
import '../../theme/app_spacing.dart';
import 'shop_item_card.dart';
import 'shop_item_detail_popup.dart';

/// 3-column shop item grid for the selected [category].
class ShopItemArea extends StatelessWidget {
  const ShopItemArea({super.key, required this.category});

  final ShopCategory category;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final items = ShopCatalog.byCategory(category);

    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: AppSpacing.shopItemGridGap,
      mainAxisSpacing: AppSpacing.shopItemGridGap,
      padding: const EdgeInsets.only(
        bottom: AppSpacing.shopItemAreaBottomPadding,
      ),
      children: [
        for (final item in items)
          ShopItemCard(
            item: item,
            owned: appState.isOwned(item.id),
            equipped: appState.equippedId(item.category) == item.id,
            onTap: () => showShopItemDetail(context, item),
          ),
      ],
    );
  }
}
