import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'app_tab_bar.dart';
import 'island_select_dim.dart';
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
    final state = context.watch<AppState>();
    final palette = state.palette;
    final selected = navigationShell.currentIndex;
    final size = MediaQuery.sizeOf(context);
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    final tabBottomGap = size.height * AppSpacing.tabBarBottomGapFactor;
    final tabHeight = size.height * AppSpacing.tabBarHeightFactor;
    final tabLeft = size.width * AppSpacing.tabBarLeftFactor;
    final tabWidth = size.width * AppSpacing.tabBarWidthFactor;
    final tabOccupied = AppSpacing.floatingTabBarOccupiedHeight(
      screenHeight: size.height,
      bottomSafeInset: bottomSafe,
    );

    // Home hosts its own wood-plus; hide shell FAB on home and while expanded.
    final showShellFab = selected != 0 && !state.homeTasksExpanded;
    final isHome = selected == 0;
    final selecting = state.islandSelecting;

    final media = MediaQuery.of(context);
    final branchMedia = media.copyWith(
      padding: media.padding.copyWith(bottom: tabOccupied),
    );

    Widget branch = MediaQuery(
      data: branchMedia,
      child: navigationShell,
    );

    // Non-home branches don't draw a full-bleed scene; keep content above the pill.
    if (!isHome) {
      branch = Padding(
        padding: EdgeInsets.only(bottom: tabOccupied),
        child: branch,
      );
    }

    return Scaffold(
      backgroundColor: palette.screenBg,
      extendBody: true,
      floatingActionButton: showShellFab
          ? Padding(
              padding: EdgeInsets.only(bottom: tabOccupied),
              child: FloatingActionButton(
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
              ),
            )
          : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Pause home sky/island animations while another tab is selected.
          TickerMode(
            enabled: isHome,
            child: branch,
          ),
          Positioned(
            left: tabLeft,
            width: tabWidth,
            bottom: bottomSafe + tabBottomGap,
            height: tabHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  ignoring: selecting,
                  child: AppTabBar(
                    selectedIndex: selected,
                    onDestinationSelected: _onTap,
                    labels: [
                      l10n.tabHome,
                      l10n.tabCharacter,
                      l10n.tabStats,
                      l10n.tabSettings,
                    ],
                  ),
                ),
                IslandSelectDim(
                  visible: selecting,
                  absorbPointers: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
