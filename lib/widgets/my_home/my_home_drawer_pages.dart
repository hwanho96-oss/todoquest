import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/my_home_furniture.dart';
import '../../models/shop_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../shop/shop_category_tabs.dart';
import '../shop/shop_item_area.dart';
import 'my_home_furniture_painter.dart';
import 'my_home_furniture_sprite.dart';
import 'my_home_names.dart';
import 'my_home_room_geometry.dart';

/// Furniture cards that toggle placement in the room.
class MyHomeFurniturePage extends StatelessWidget {
  const MyHomeFurniturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final items = state.myHomeFurniture;

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.6,
      padding: EdgeInsets.zero,
      children: [
        for (final item in items)
          _Card(
            selected: item.placed,
            onTap: () => state.toggleFurniturePlaced(item.id),
            child: Row(
              children: [
                Expanded(
                  child: MyHomeFurnitureSprite.supports(item.id)
                      ? MyHomeFurnitureSprite(
                          id: item.id,
                          label: myHomeFurnitureName(l10n, item.id),
                          viewportWidth: MediaQuery.sizeOf(context).width,
                          thumbnail: true,
                        )
                      : CustomPaint(
                          painter: MyHomeFurniturePainter(
                            id: item.id,
                            dragging: false,
                          ),
                          child: const SizedBox.expand(),
                        ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        myHomeFurnitureName(l10n, item.id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.inkPixel,
                        ),
                      ),
                      Text(
                        item.placed ? l10n.myHomePlaced : l10n.myHomeStored,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Existing shop categories and items for buying, equipping, and unequipping.
class MyHomeWardrobePage extends StatefulWidget {
  const MyHomeWardrobePage({super.key});

  @override
  State<MyHomeWardrobePage> createState() => _MyHomeWardrobePageState();
}

class _MyHomeWardrobePageState extends State<MyHomeWardrobePage> {
  ShopCategory _category = ShopCategory.top;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShopCategoryTabs(
          selected: _category,
          onChanged: (category) => setState(() => _category = category),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: ShopItemArea(category: _category)),
      ],
    );
  }
}

/// Room background theme cards.
class MyHomeBackgroundPage extends StatelessWidget {
  const MyHomeBackgroundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (final id in MyHomeFurniture.themeIds)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _Card(
              selected: state.myHomeThemeId == id,
              onTap: () => state.setMyHomeTheme(id),
              child: Row(
                children: [
                  _ThemeSwatch(colors: MyHomeThemeColors.of(id)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      myHomeThemeName(l10n, id),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.inkPixel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.colors});

  final MyHomeThemeColors colors;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: SizedBox(
        height: AppSpacing.myHomeTopButtonHeight,
        child: AspectRatio(
          aspectRatio: 1.6,
          child: Row(
            children: [
              Expanded(child: ColoredBox(color: colors.leftWall)),
              Expanded(child: ColoredBox(color: colors.rightWall)),
              Expanded(child: ColoredBox(color: colors.floor)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.myHomeOverlayButton,
          borderRadius: BorderRadius.circular(AppSpacing.myHomeCardRadius),
          border: Border.all(
            color: selected
                ? AppColors.myHomeDragHighlight
                : AppColors.myHomeOutline,
            width: selected
                ? AppSpacing.myHomeSelectedBorderWidth
                : AppSpacing.myHomeOutlineWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: child,
        ),
      ),
    );
  }
}
