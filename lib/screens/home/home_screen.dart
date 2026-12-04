import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/art_assets.dart';
import '../../widgets/home_scene.dart';
import '../../widgets/home_task_area.dart';

/// Home layout: top task band + middle scene. Bottom tabs live in [MainShell].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    final backgroundId = palette.id.isEmpty
        ? ArtAssets.defaultBackgroundId
        : palette.id;

    return ColoredBox(
      color: palette.screenBg,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeTaskArea(palette: palette),
            Expanded(
              child: HomeScene(
                palette: palette,
                backgroundId: backgroundId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
