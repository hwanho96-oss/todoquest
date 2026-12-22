import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_weapon_shop_sections.dart';

/// Category tabs with a yellow underline under the selected tab.
class WeaponShopTabs extends StatelessWidget {
  const WeaponShopTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final WeaponShopFilter selected;
  final ValueChanged<WeaponShopFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          for (final filter in WeaponShopFilter.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(filter),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      weaponShopFilterLabel(l10n, filter),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        color: filter == selected
                            ? AppColors.white
                            : AppColors.myHomeWardrobeMutedText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      height: AppSpacing.myHomeWeaponShopUnderlineHeight,
                      color: filter == selected
                          ? AppColors.myHomeWardrobeAccent
                          : AppColors.transparent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Toggle between the shop listing and the owned weapons.
class WeaponShopModeToggle extends StatelessWidget {
  const WeaponShopModeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final WeaponShopMode selected;
  final ValueChanged<WeaponShopMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      WeaponShopMode.shop: l10n.myHomeWeaponShopModeShop,
      WeaponShopMode.owned: l10n.myHomeWeaponShopOwnedWeapons,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final entry in labels.entries)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: GestureDetector(
                  key: ValueKey('my_home_weapon_shop_mode_${entry.key.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(entry.key),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: entry.key == selected
                          ? AppColors.myHomeWardrobeAccent
                          : AppColors.myHomeWardrobeFilterInactive,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: entry.key == selected
                              ? AppColors.myHomeWardrobePanel
                              : AppColors.myHomeWardrobeMutedText,
                        ),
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
