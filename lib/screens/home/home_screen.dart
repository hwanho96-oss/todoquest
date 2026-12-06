import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/art_assets.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_scene.dart';
import '../../widgets/home_task_area.dart';
import '../../widgets/island_select_dim.dart';
import '../../widgets/memory_card.dart';
import '../../widgets/wood_plus_button.dart';

/// Home layout: scene backdrop + header + expandable task band.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<double> _expandProgress = ValueNotifier<double>(0);

  @override
  void dispose() {
    _expandProgress.dispose();
    super.dispose();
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

    return ColoredBox(
      color: palette.screenBg,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final bodyHeight = (h - tabOccupied).clamp(0.0, h);
            final screenHeight = MediaQuery.sizeOf(context).height;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed scene so sky shows beside / under the floating pill.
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ValueListenableBuilder<double>(
                        valueListenable: _expandProgress,
                        builder: (context, t, _) {
                          final visible = (1 - t).clamp(0.0, 1.0);
                          // Bottom-anchored so the header rides on the panel's
                          // top edge instead of staying pinned to the screen top.
                          return ClipRect(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              heightFactor: visible,
                              child: Opacity(
                                opacity: visible,
                                child: Stack(
                                  children: [
                                    IgnorePointer(
                                      ignoring: selecting,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          SizedBox(
                                            height: screenHeight *
                                                AppSpacing.headerTopInsetFactor,
                                          ),
                                          HomeHeader(palette: palette),
                                          SizedBox(
                                            height: screenHeight *
                                                AppSpacing
                                                    .collapsedTaskPanelTopGapFactor,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: IslandSelectDim(
                                        visible: selecting,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: IgnorePointer(
                          ignoring: selecting,
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              HomeTaskArea(
                                expandProgress: _expandProgress,
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: AppSpacing.collapsedTaskAreaHeight(
                                  screenHeight,
                                ),
                                child: IslandSelectDim(visible: selecting),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _expandProgress,
                  builder: (context, t, _) {
                    final visible = (1 - t).clamp(0.0, 1.0);
                    return Positioned(
                      left: w * AppSpacing.memoryLeftFactor,
                      bottom: tabOccupied +
                          bodyHeight * AppSpacing.memoryBottomFromTabFactor,
                      width: w * AppSpacing.memoryWidthFactor,
                      height: bodyHeight * AppSpacing.memoryHeightInHomeFactor,
                      child: IgnorePointer(
                        ignoring: t > 0 || selecting,
                        child: Opacity(
                          opacity: visible,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MemoryCard(
                                title: l10n.memoryCardTitle,
                                subtitle: l10n.memoryCardSubtitle,
                              ),
                              IslandSelectDim(visible: selecting),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _expandProgress,
                  builder: (context, t, _) {
                    final visible = (1 - t).clamp(0.0, 1.0);
                    return Positioned(
                      left: w * AppSpacing.plusLeftFactor,
                      bottom: tabOccupied +
                          bodyHeight * AppSpacing.plusBottomFromTabFactor,
                      width: w * AppSpacing.plusWidthFactor,
                      height: bodyHeight * AppSpacing.plusHeightInHomeFactor,
                      child: IgnorePointer(
                        ignoring: t > 0 || selecting,
                        child: Opacity(
                          opacity: visible,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WoodPlusButton(
                                tooltip: l10n.createQuest,
                                onPressed: () => context.push('/create'),
                              ),
                              IslandSelectDim(visible: selecting),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: tabOccupied + AppSpacing.islandSelectDoneBottomGap,
                  child: IgnorePointer(
                    ignoring: !selecting,
                    child: AnimatedSlide(
                      offset: selecting ? Offset.zero : const Offset(0, 1.4),
                      duration: selecting
                          ? AppDurations.islandDoneBounceDuration
                          : AppDurations.islandDoneHideDuration,
                      curve: selecting
                          ? AppDurations.islandDoneBounceCurve
                          : Curves.easeIn,
                      child: AnimatedOpacity(
                        opacity: selecting ? 1 : 0,
                        duration: selecting
                            ? AppDurations.islandDoneBounceDuration
                            : AppDurations.islandDoneHideDuration,
                        child: Center(
                          child: Material(
                            color: AppColors.toastBg,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusCard),
                            child: InkWell(
                              onTap: selecting
                                  ? () => state.confirmIslandSelection()
                                  : null,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusCard),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      AppSpacing.islandSelectDonePaddingH,
                                  vertical:
                                      AppSpacing.islandSelectDonePaddingV,
                                ),
                                child: Text(
                                  l10n.islandSelectDone,
                                  style: AppTextStyles.chapterTitle.copyWith(
                                    color: AppColors.goldHi,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
