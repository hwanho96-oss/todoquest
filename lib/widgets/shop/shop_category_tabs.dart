import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Shop item categories shown as underlining tabs.
enum ShopCategory {
  top,
  bottom,
  weapon,
  background,
}

/// Four shop category tabs; selection is local UI state only.
class ShopCategoryTabs extends StatefulWidget {
  const ShopCategoryTabs({super.key});

  @override
  State<ShopCategoryTabs> createState() => _ShopCategoryTabsState();
}

class _ShopCategoryTabsState extends State<ShopCategoryTabs> {
  ShopCategory _selected = ShopCategory.top;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = <ShopCategory, String>{
      ShopCategory.top: l10n.shopTabTop,
      ShopCategory.bottom: l10n.shopTabBottom,
      ShopCategory.weapon: l10n.shopTabWeapon,
      ShopCategory.background: l10n.shopTabBackground,
    };

    return SizedBox(
      height: AppSpacing.shopCategoryHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.shopCategoryTabPaddingTop,
            ),
            child: Row(
              children: [
                for (final category in ShopCategory.values)
                  Expanded(
                    child: _ShopCategoryTab(
                      label: labels[category]!,
                      selected: category == _selected,
                      onTap: () => setState(() => _selected = category),
                      align: switch (category) {
                        ShopCategory.top => CrossAxisAlignment.start,
                        ShopCategory.background => CrossAxisAlignment.end,
                        _ => CrossAxisAlignment.center,
                      },
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          const ColoredBox(
            color: AppColors.white18,
            child: SizedBox(
              height: AppSpacing.shopCategoryDividerHeight,
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopCategoryTab extends StatelessWidget {
  const _ShopCategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.align,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final style = selected
        ? AppTextStyles.shopTabSelected.copyWith(color: AppColors.white)
        : AppTextStyles.shopTabUnselected.copyWith(color: AppColors.white55);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
          const SizedBox(height: AppSpacing.shopCategoryUnderlineGap),
          DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? AppColors.rewardGold : AppColors.transparent,
              borderRadius: BorderRadius.circular(
                AppSpacing.shopCategoryUnderlineRadius,
              ),
            ),
            child: const SizedBox(
              width: AppSpacing.shopCategoryUnderlineWidth,
              height: AppSpacing.shopCategoryUnderlineHeight,
            ),
          ),
        ],
      ),
    );
  }
}
