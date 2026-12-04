import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';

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

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        backgroundColor: palette.screenBg,
        indicatorColor: palette.fieldBg,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              size: AppSpacing.navIconSize,
              color: palette.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.home,
              size: AppSpacing.navIconSize,
              color: palette.textPrimary,
            ),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
              size: AppSpacing.navIconSize,
              color: palette.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.person,
              size: AppSpacing.navIconSize,
              color: palette.textPrimary,
            ),
            label: l10n.tabCharacter,
          ),
          NavigationDestination(
            icon: Icon(
              Icons.bar_chart_outlined,
              size: AppSpacing.navIconSize,
              color: palette.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.bar_chart,
              size: AppSpacing.navIconSize,
              color: palette.textPrimary,
            ),
            label: l10n.tabStats,
          ),
          NavigationDestination(
            icon: Icon(
              Icons.settings_outlined,
              size: AppSpacing.navIconSize,
              color: palette.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.settings,
              size: AppSpacing.navIconSize,
              color: palette.textPrimary,
            ),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}
