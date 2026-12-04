import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_scene.dart';
import '../../widgets/home_task_area.dart';
import '../../widgets/memory_card.dart';
import '../../widgets/wood_plus_button.dart';

/// Home layout: scene backdrop + header + expandable task band.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);
    final palette = state.palette;
    final backgroundId = palette.id.isEmpty
        ? ArtAssets.defaultBackgroundId
        : palette.id;
    final tasksExpanded = state.homeTasksExpanded;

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
                      if (!tasksExpanded) ...[
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height *
                              AppSpacing.headerTopInsetFactor,
                        ),
                        HomeHeader(palette: palette),
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height *
                              AppSpacing.collapsedTaskPanelTopGapFactor,
                        ),
                      ],
                      const Expanded(
                        child: HomeTaskArea(),
                      ),
                    ],
                  ),
                ),
                if (!tasksExpanded)
                  Positioned(
                    left: w * AppSpacing.memoryLeftFactor,
                    bottom: tabOccupied +
                        bodyHeight * AppSpacing.memoryBottomFromTabFactor,
                    width: w * AppSpacing.memoryWidthFactor,
                    height: bodyHeight * AppSpacing.memoryHeightInHomeFactor,
                    child: MemoryCard(
                      title: l10n.memoryCardTitle,
                      subtitle: l10n.memoryCardSubtitle,
                    ),
                  ),
                if (!tasksExpanded)
                  Positioned(
                    left: w * AppSpacing.plusLeftFactor,
                    bottom: tabOccupied +
                        bodyHeight * AppSpacing.plusBottomFromTabFactor,
                    width: w * AppSpacing.plusWidthFactor,
                    height: bodyHeight * AppSpacing.plusHeightInHomeFactor,
                    child: WoodPlusButton(
                      tooltip: l10n.createQuest,
                      onPressed: () => context.push('/create'),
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
