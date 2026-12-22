import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../state/shop_catalog.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_wardrobe_card.dart';

enum MyHomeWardrobeTab { mine, top, bottom, weapon }

enum MyHomeWardrobeFilter { all, owned, unowned }

String myHomeWardrobeTabLabel(AppLocalizations l10n, MyHomeWardrobeTab tab) {
  return switch (tab) {
    MyHomeWardrobeTab.mine => l10n.myHomeWardrobeMyClothes,
    MyHomeWardrobeTab.top => l10n.shopTabTop,
    MyHomeWardrobeTab.bottom => l10n.shopTabBottom,
    MyHomeWardrobeTab.weapon => l10n.shopTabWeapon,
  };
}

/// Dark slate wardrobe panel opened by tapping the wardrobe in My Home.
class WardrobeOverlay extends StatefulWidget {
  const WardrobeOverlay({super.key, required this.open, required this.onClose});

  final bool open;
  final VoidCallback onClose;

  @override
  State<WardrobeOverlay> createState() => _WardrobeOverlayState();
}

class _WardrobeOverlayState extends State<WardrobeOverlay> {
  MyHomeWardrobeTab _tab = MyHomeWardrobeTab.mine;
  MyHomeWardrobeFilter _filter = MyHomeWardrobeFilter.all;

  List<ShopItem> _items(AppState state) {
    final source = switch (_tab) {
      MyHomeWardrobeTab.mine => ShopCatalog.items.where(
        (item) => state.isOwned(item.id),
      ),
      MyHomeWardrobeTab.top => ShopCatalog.byCategory(ShopCategory.top),
      MyHomeWardrobeTab.bottom => ShopCatalog.byCategory(ShopCategory.bottom),
      MyHomeWardrobeTab.weapon => ShopCatalog.byCategory(ShopCategory.weapon),
    };
    return [
      for (final item in source)
        if (_filter == MyHomeWardrobeFilter.all ||
            (_filter == MyHomeWardrobeFilter.owned) == state.isOwned(item.id))
          item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final items = _items(state);
    final size = MediaQuery.sizeOf(context);
    const radius = Radius.circular(AppSpacing.myHomeWardrobePanelRadius);

    return Visibility(
      visible: widget.open,
      child: IgnorePointer(
        ignoring: !widget.open,
        child: AnimatedOpacity(
          opacity: widget.open ? 1 : 0,
          duration: AppDurations.myHomeDrawerDuration,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                key: const ValueKey('my_home_wardrobe_scrim'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: const ColoredBox(color: AppColors.myHomeWardrobeScrim),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          size.height *
                          AppSpacing.myHomeWardrobeOverlayHeightFactor,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MyHomeWardrobeHeader(
                          lightPower: state.gold,
                          onClose: widget.onClose,
                        ),
                        MyHomeWardrobeTabs(
                          selected: _tab,
                          onChanged: (tab) => setState(() => _tab = tab),
                        ),
                        Flexible(
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: AppColors.myHomeWardrobePanel,
                              borderRadius: BorderRadius.only(
                                topRight: radius,
                                bottomLeft: radius,
                                bottomRight: radius,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _filterRow(l10n, items.length),
                                  const SizedBox(height: AppSpacing.sm),
                                  Flexible(child: _grid(state, items)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterRow(AppLocalizations l10n, int count) {
    final labels = {
      MyHomeWardrobeFilter.all: l10n.myHomeWardrobeFilterAll,
      MyHomeWardrobeFilter.owned: l10n.myHomeWardrobeFilterOwned,
      MyHomeWardrobeFilter.unowned: l10n.myHomeWardrobeFilterUnowned,
    };
    return Row(
      children: [
        for (final entry in labels.entries)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _filter = entry.key),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: entry.key == _filter
                      ? AppColors.myHomeWardrobeAccent
                      : AppColors.myHomeWardrobeFilterInactive,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: entry.key == _filter
                          ? AppColors.myHomeWardrobePanel
                          : AppColors.myHomeWardrobeMutedText,
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: Text(
            l10n.myHomeWardrobeItemCount(
              myHomeWardrobeTabLabel(l10n, _tab),
              count,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(
              color: AppColors.myHomeWardrobeMutedText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _grid(AppState state, List<ShopItem> items) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: AppSpacing.myHomeWardrobeGridColumns,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      padding: EdgeInsets.zero,
      childAspectRatio: AppSpacing.myHomeWardrobeCardAspect,
      children: [
        for (final item in items)
          MyHomeWardrobeCard(
            item: item,
            owned: state.isOwned(item.id),
            equipped: state.equippedId(item.category) == item.id,
          ),
      ],
    );
  }
}
