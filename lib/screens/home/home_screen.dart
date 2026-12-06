import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import '../../widgets/create/create_menu_sheet.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_scene.dart';
import '../../widgets/home_task_area.dart';
import '../../widgets/memory_card.dart';
import '../../widgets/wood_plus_button.dart';

/// Home layout: scene backdrop + header + collapsed task band, with the
/// fullscreen task sheet dropping from the screen top above everything.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: AppDurations.homeSheetExpandDuration,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onExpandStatus);
  }

  @override
  void dispose() {
    _expandController.removeStatusListener(_onExpandStatus);
    _expandController.dispose();
    super.dispose();
  }

  void _onExpandStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      context.read<AppState>().setHomeTasksExpanded(true);
    } else if (status == AnimationStatus.dismissed) {
      context.read<AppState>().setHomeTasksExpanded(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final palette = state.palette;
    final backgroundId = palette.id.isEmpty
        ? ArtAssets.defaultBackgroundId
        : palette.id;
    final selecting = state.islandSelecting;

    // Injected by MainShell: floating tab bar + bottom gap (+ device safe).
    final tabOccupied = MediaQuery.paddingOf(context).bottom;
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return ColoredBox(
      color: palette.screenBg,
      child: LayoutBuilder(
        builder: (context, outer) {
          // Cyan: sheet bottom y=776, tab bar top y=805 → 29px gap above tab bar.
          final sheetBottomInset =
              screenHeight *
              (AppSpacing.expandedSheetBottomGap / AppSpacing.designHeight);
          final sheetFullHeight =
              (outer.maxHeight - tabOccupied - sheetBottomInset).clamp(
                0.0,
                outer.maxHeight,
              );

          return Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    final bodyHeight = (h - tabOccupied).clamp(0.0, h);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // Full-bleed scene so sky shows beside / under the
                        // floating pill.
                        HomeScene(
                          palette: palette,
                          backgroundId: backgroundId,
                          islandId: state.islandId,
                          characterId: state.characterId,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          bottom: tabOccupied,
                          child: IgnorePointer(
                            ignoring: selecting,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height:
                                      screenHeight *
                                      AppSpacing.headerTopInsetFactor,
                                ),
                                HomeHeader(palette: palette),
                                SizedBox(
                                  height:
                                      screenHeight *
                                      AppSpacing.collapsedTaskPanelTopGapFactor,
                                ),
                                Expanded(
                                  child: HomeTaskArea(
                                    expandController: _expandController,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ValueListenableBuilder<double>(
                          valueListenable: _expandController,
                          builder: (context, t, _) {
                            final visible = (1 - t).clamp(0.0, 1.0);
                            return Positioned(
                              left: w * AppSpacing.memoryLeftFactor,
                              bottom:
                                  tabOccupied +
                                  bodyHeight *
                                      AppSpacing.memoryBottomFromTabFactor,
                              width: w * AppSpacing.memoryWidthFactor,
                              height:
                                  bodyHeight *
                                  AppSpacing.memoryHeightInHomeFactor,
                              child: IgnorePointer(
                                ignoring: t > 0 || selecting,
                                child: Opacity(
                                  opacity: visible,
                                  child: MemoryCard(
                                    title: l10n.memoryCardTitle,
                                    subtitle: l10n.memoryCardSubtitle,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        ValueListenableBuilder<double>(
                          valueListenable: _expandController,
                          builder: (context, t, _) {
                            final visible = (1 - t).clamp(0.0, 1.0);
                            return Positioned(
                              left: w * AppSpacing.plusLeftFactor,
                              bottom:
                                  tabOccupied +
                                  bodyHeight *
                                      AppSpacing.plusBottomFromTabFactor,
                              width: w * AppSpacing.plusWidthFactor,
                              height:
                                  bodyHeight *
                                  AppSpacing.plusHeightInHomeFactor,
                              child: IgnorePointer(
                                ignoring: t > 0 || selecting,
                                child: Opacity(
                                  opacity: visible,
                                  child: WoodPlusButton(
                                    tooltip: l10n.createQuest,
                                    onPressed: () =>
                                        showCreateMenuSheet(context),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: sheetFullHeight,
                child: HomeTaskSheet(
                  controller: _expandController,
                  fullHeight: sheetFullHeight,
                  topInset: statusBarHeight,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
