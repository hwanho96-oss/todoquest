import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_scene.dart';
import '../../widgets/home_task_area.dart';

/// Home layout: scene backdrop + header + expandable task band.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final palette = state.palette;
    final backgroundId = palette.id.isEmpty
        ? ArtAssets.defaultBackgroundId
        : palette.id;

    return ColoredBox(
      color: palette.screenBg,
      child: SafeArea(
        bottom: false,
        child: Stack(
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
          ],
        ),
      ),
    );
  }
}
