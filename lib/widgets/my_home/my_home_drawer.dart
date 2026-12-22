import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_drawer_pages.dart';

enum MyHomeDrawerTab { furniture, wardrobe, background, pet }

/// Half-height shop drawer that slides up from the bottom of My Home.
class MyHomeDrawer extends StatelessWidget {
  const MyHomeDrawer({
    super.key,
    required this.open,
    required this.tab,
    required this.onTabChanged,
    required this.onClose,
  });

  final bool open;
  final MyHomeDrawerTab tab;
  final ValueChanged<MyHomeDrawerTab> onTabChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final height = size.height * AppSpacing.myHomeDrawerHeightFactor;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final labels = {
      MyHomeDrawerTab.furniture: l10n.myHomeDrawerFurniture,
      MyHomeDrawerTab.wardrobe: l10n.myHomeDrawerWardrobe,
      MyHomeDrawerTab.background: l10n.myHomeDrawerBackground,
      MyHomeDrawerTab.pet: l10n.myHomeDrawerPet,
    };

    return AnimatedPositioned(
      duration: AppDurations.myHomeDrawerDuration,
      curve: AppDurations.myHomeDrawerCurve,
      left: 0,
      right: 0,
      height: height,
      bottom: open ? 0 : -height,
      child: IgnorePointer(
        ignoring: !open,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.myHomeDrawer,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.myHomeDrawerRadius),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              bottomInset + AppSpacing.sm,
            ),
            child: Column(
              children: [
                Semantics(
                  button: true,
                  label: l10n.myHomeCloseDrawer,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClose,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.handleHitPadding,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.white50,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusHandle,
                          ),
                        ),
                        child: SizedBox(
                          width:
                              size.width *
                              AppSpacing.myHomeDrawerHandleWidthFactor,
                          height: AppSpacing.handleHeight,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final entry in labels.entries)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTabChanged(entry.key),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  entry.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style:
                                      (entry.key == tab
                                              ? AppTextStyles.shopTabSelected
                                              : AppTextStyles.shopTabUnselected)
                                          .copyWith(
                                            color: entry.key == tab
                                                ? AppColors.inkPixel
                                                : AppColors.inkSecondary,
                                          ),
                                ),
                                const SizedBox(
                                  height: AppSpacing.shopCategoryUnderlineGap,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: entry.key == tab
                                        ? AppColors.rewardGold
                                        : AppColors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.shopCategoryUnderlineRadius,
                                    ),
                                  ),
                                  child: const SizedBox(
                                    width:
                                        AppSpacing.shopCategoryUnderlineWidth,
                                    height:
                                        AppSpacing.shopCategoryUnderlineHeight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(child: _page(l10n)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(AppLocalizations l10n) {
    switch (tab) {
      case MyHomeDrawerTab.furniture:
        return const MyHomeFurniturePage();
      case MyHomeDrawerTab.wardrobe:
        return const MyHomeWardrobePage();
      case MyHomeDrawerTab.background:
        return const MyHomeBackgroundPage();
      case MyHomeDrawerTab.pet:
        return Center(
          child: Text(
            l10n.myHomePetComingSoon,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(color: AppColors.inkPixel),
          ),
        );
    }
  }
}
