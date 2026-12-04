import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'safe_asset_image.dart';

/// Bottom-tab shell: Home, Character, Stats, Settings.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final selected = navigationShell.currentIndex;

    // Home hosts its own wood-plus at the cyan position; keep FAB on other tabs.
    final showShellFab = selected != 0;

    return Scaffold(
      body: navigationShell,
      floatingActionButton: showShellFab
          ? FloatingActionButton(
              onPressed: () => context.push('/create'),
              backgroundColor: palette.fieldBg,
              elevation: 2,
              tooltip: l10n.createQuest,
              child: SafeAssetImage(
                assetPath: ArtAssets.iconPlusWood,
                label: l10n.createQuest,
                width: AppSpacing.navIconSizeSelected,
                height: AppSpacing.navIconSizeSelected,
                fit: BoxFit.contain,
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: _onTap,
        backgroundColor: palette.screenBg,
        indicatorColor: palette.fieldBg,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: _TabIcon(
              assetPath: ArtAssets.tabHome,
              label: l10n.tabHome,
              selected: false,
            ),
            selectedIcon: _TabIcon(
              assetPath: ArtAssets.tabHome,
              label: l10n.tabHome,
              selected: true,
            ),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: _TabIcon(
              assetPath: ArtAssets.tabCharacter,
              label: l10n.tabCharacter,
              selected: false,
            ),
            selectedIcon: _TabIcon(
              assetPath: ArtAssets.tabCharacter,
              label: l10n.tabCharacter,
              selected: true,
            ),
            label: l10n.tabCharacter,
          ),
          NavigationDestination(
            icon: _TabIcon(
              assetPath: ArtAssets.tabAnalysis,
              label: l10n.tabStats,
              selected: false,
            ),
            selectedIcon: _TabIcon(
              assetPath: ArtAssets.tabAnalysis,
              label: l10n.tabStats,
              selected: true,
            ),
            label: l10n.tabStats,
          ),
          NavigationDestination(
            icon: _TabIcon(
              assetPath: ArtAssets.tabSettings,
              label: l10n.tabSettings,
              selected: false,
            ),
            selectedIcon: _TabIcon(
              assetPath: ArtAssets.tabSettings,
              label: l10n.tabSettings,
              selected: true,
            ),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({
    required this.assetPath,
    required this.label,
    required this.selected,
  });

  final String assetPath;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final size = selected
        ? AppSpacing.navIconSizeSelected
        : AppSpacing.navIconSize;

    return Opacity(
      opacity: selected ? 1 : 0.7,
      child: SafeAssetImage(
        assetPath: assetPath,
        label: label,
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
