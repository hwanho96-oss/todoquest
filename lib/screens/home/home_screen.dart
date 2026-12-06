import 'dart:async';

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

  /// Last seen [AppState.taskOverviewTick]; null until the first build.
  int? _seenOverviewTick;

  /// True from a task-overview request until the user takes over or it closes.
  bool _overviewArmed = false;

  Timer? _autoCloseTimer;

  @override
  void initState() {
    super.initState();
    _expandController =
        AnimationController(
            vsync: this,
            duration: AppDurations.homeSheetExpandDuration,
            animationBehavior: AnimationBehavior.preserve,
          )
          ..addStatusListener(_onExpandStatus)
          ..addListener(_onExpandValue);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = Provider.of<AppState>(context).taskOverviewTick;
    final seen = _seenOverviewTick;
    _seenOverviewTick = tick;
    if (seen != null && seen != tick) _openTaskOverview();
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    _expandController.removeStatusListener(_onExpandStatus);
    _expandController.removeListener(_onExpandValue);
    _expandController.dispose();
    super.dispose();
  }

  /// Shows the full task list briefly after a task was created.
  void _openTaskOverview() {
    if (context.read<AppState>().islandSelecting) return;
    _overviewArmed = true;
    _autoCloseTimer?.cancel();
    if (_expandController.value >= 1) {
      _startAutoCloseTimer();
    } else {
      // Timer starts once the sheet reports `completed`.
      _expandController.forward();
    }
  }

  void _startAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = Timer(AppDurations.taskOverviewAutoClose, () {
      if (!mounted || !_overviewArmed) return;
      _overviewArmed = false;
      _expandController.animateBack(
        0,
        duration: AppDurations.homeSheetCollapseDuration,
        curve: AppDurations.homeSheetCollapseCurve,
      );
    });
  }

  void _cancelOverview() {
    _overviewArmed = false;
    _autoCloseTimer?.cancel();
    _autoCloseTimer = null;
  }

  /// A handle drag stops the controller between 0 and 1: user took over.
  void _onExpandValue() {
    final v = _expandController.value;
    if (_overviewArmed && !_expandController.isAnimating && v > 0 && v < 1) {
      _cancelOverview();
    }
  }

  void _onExpandStatus(AnimationStatus status) {
    final state = context.read<AppState>();
    switch (status) {
      case AnimationStatus.completed:
        state.setHomeTasksExpanded(true);
        if (_overviewArmed) _startAutoCloseTimer();
      case AnimationStatus.dismissed:
        _cancelOverview();
        state.setHomeTasksExpanded(false);
      case AnimationStatus.reverse:
        // Handle tap / drag release collapse cancels the pending auto-close.
        if (_overviewArmed) _cancelOverview();
      case AnimationStatus.forward:
        break;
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
