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

    return ColoredBox(
      color: palette.screenBg,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                HomeScene(
                  palette: palette,
                  backgroundId: backgroundId,
                  islandId: state.islandId,
                  characterId: state.characterId,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height *
                          AppSpacing.headerTopInsetFactor,
                    ),
                    HomeHeader(palette: palette),
                    const Expanded(
                      child: HomeTaskArea(),
                    ),
                  ],
                ),
                Positioned(
                  left: w * AppSpacing.memoryLeftFactor,
                  bottom: h * AppSpacing.memoryBottomFromTabFactor,
                  width: w * AppSpacing.memoryWidthFactor,
                  height: h * AppSpacing.memoryHeightInHomeFactor,
                  child: MemoryCard(
                    title: l10n.memoryCardTitle,
                    subtitle: l10n.memoryCardSubtitle,
                  ),
                ),
                Positioned(
                  left: w * AppSpacing.plusLeftFactor,
                  bottom: h * AppSpacing.plusBottomFromTabFactor,
                  width: w * AppSpacing.plusWidthFactor,
                  height: h * AppSpacing.plusHeightInHomeFactor,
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
