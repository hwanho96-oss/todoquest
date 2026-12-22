import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';
import 'app_tab_bar.dart';
import 'create/create_menu_sheet.dart';
import 'wood_plus_button.dart';
import 'wood_plus_layout.dart';

/// Bottom-tab shell: Home, Social, Calendar, My Home.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(BuildContext context, int index) {
    if (index != navigationShell.currentIndex) {
      context.read<AnalyticsService>().logScreenView(
        AnalyticsValues.tabScreens[index],
      );
    }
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

    // Home hosts its own wood-plus; hide shell FAB on home, My Home,
    // and while the task sheet is expanded.
    final isHome = selected == 0;
    final isMyHome = selected == 3;
    final showShellFab = !isHome && !isMyHome && !state.homeTasksExpanded;
    final fullScreen = isHome || isMyHome;
    final selecting = state.islandSelecting;

    final media = MediaQuery.of(context);
    final branchMedia = media.copyWith(
      padding: media.padding.copyWith(bottom: tabOccupied),
    );

    Widget branch = MediaQuery(data: branchMedia, child: navigationShell);

    // Social and calendar don't draw a full-bleed scene; keep them above the pill.
    if (!fullScreen) {
      branch = Padding(
        padding: EdgeInsets.only(bottom: tabOccupied),
        child: branch,
      );
    }

    return Scaffold(
      backgroundColor: palette.screenBg,
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Keep animations running on the full-screen home and My Home tabs.
          TickerMode(enabled: fullScreen, child: branch),
          if (showShellFab)
            Positioned.fromRect(
              rect: woodPlusRect(
                screen: size,
                topInset: media.padding.top,
                tabOccupied: tabOccupied,
              ),
              child: WoodPlusButton(
                tooltip: l10n.createQuest,
                onPressed: () => showCreateMenuSheet(context),
              ),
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
                    onDestinationSelected: (index) => _onTap(context, index),
                    labels: [
                      l10n.tabHome,
                      l10n.tabSocial,
                      l10n.tabCalendar,
                      l10n.tabMyHome,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
