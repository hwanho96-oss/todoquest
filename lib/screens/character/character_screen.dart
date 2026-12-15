import 'package:flutter/material.dart';

import '../../models/shop_category.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/shop/shop_category_tabs.dart';
import '../../widgets/shop/shop_character_slot.dart';
import '../../widgets/shop/shop_item_area.dart';
import '../../widgets/shop/shop_top_row.dart';

/// Character tab shop layout (UI shell + category-driven item grid).
class CharacterScreen extends StatefulWidget {
  const CharacterScreen({super.key});

  @override
  State<CharacterScreen> createState() => _CharacterScreenState();
}

class _CharacterScreenState extends State<CharacterScreen> {
  ShopCategory _category = ShopCategory.top;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.shopBackground,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final side = width * AppSpacing.shopSideFactor;

            return Stack(
              children: [
                Positioned(
                  left: side,
                  right: side,
                  top: height *
                      AppSpacing.shopBodyTopFactor(
                        AppSpacing.shopTopRowDesignY,
                      ),
                  height: AppSpacing.shopTopRowHeight,
                  child: const ShopTopRow(),
                ),
                Positioned(
                  left: width * AppSpacing.shopCharacterLeftFactor,
                  top: height *
                      AppSpacing.shopBodyTopFactor(
                        AppSpacing.shopCharacterDesignY,
                      ),
                  width: width * AppSpacing.shopCharacterWidthFactor,
                  height: AppSpacing.shopCharacterHeight,
                  child: const ShopCharacterSlot(),
                ),
                Positioned(
                  left: side,
                  top: height *
                      AppSpacing.shopBodyTopFactor(
                        AppSpacing.shopCategoryDesignY,
                      ),
                  width: width * AppSpacing.shopCategoryWidthFactor,
                  height: AppSpacing.shopCategoryHeight,
                  child: ShopCategoryTabs(
                    selected: _category,
                    onChanged: (category) =>
                        setState(() => _category = category),
                  ),
                ),
                Positioned(
                  left: side,
                  top: height *
                      AppSpacing.shopBodyTopFactor(AppSpacing.shopItemsDesignY),
                  width: width * AppSpacing.shopItemsWidthFactor,
                  bottom: 0,
                  child: ShopItemArea(category: _category),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
