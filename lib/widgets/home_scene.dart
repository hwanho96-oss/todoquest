import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'character_layer.dart';
import 'island_layer.dart';
import 'safe_asset_image.dart';

/// Middle home scene: background + island + character (art still swappable).
class HomeScene extends StatelessWidget {
  const HomeScene({
    super.key,
    required this.palette,
    this.backgroundId = ArtAssets.defaultBackgroundId,
    this.islandId = ArtAssets.defaultIslandId,
    this.characterId = ArtAssets.defaultCharacterId,
  });

  final BackgroundPalette palette;
  final String backgroundId;
  final String islandId;
  final String characterId;

  @override
  Widget build(BuildContext context) {
    final backgroundPath =
        palette.imageAsset ?? ArtAssets.background(backgroundId);
    final islandPath = ArtAssets.island(islandId);
    final characterPath = ArtAssets.character(characterId);
    final anchor = ArtAssets.characterAnchor(characterId);

    return ColoredBox(
      color: palette.screenBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SafeAssetImage(
            assetPath: backgroundPath,
            label: backgroundId,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.md,
              ),
              child: _IslandWithCharacter(
                islandPath: islandPath,
                islandLabel: islandId,
                characterPath: characterPath,
                characterLabel: characterId,
                anchor: anchor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IslandWithCharacter extends StatelessWidget {
  const _IslandWithCharacter({
    required this.islandPath,
    required this.islandLabel,
    required this.characterPath,
    required this.characterLabel,
    required this.anchor,
  });

  final String islandPath;
  final String islandLabel;
  final String characterPath;
  final String characterLabel;
  final ArtAnchor anchor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final islandWidth =
            constraints.maxWidth * AppSpacing.islandWidthFactor;
        final islandHeight = islandWidth * 0.55;
        final characterWidth =
            islandWidth * AppSpacing.characterWidthFactor;
        final characterHeight = characterWidth * 1.05;

        final characterLeft = islandWidth * anchor.x - characterWidth / 2;
        final characterTop = islandHeight * anchor.y - characterHeight;

        return SizedBox(
          width: islandWidth,
          height: islandHeight + characterHeight * 0.35,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: islandHeight,
                child: IslandLayer(
                  child: SafeAssetImage(
                    assetPath: islandPath,
                    label: islandLabel,
                    width: islandWidth,
                    height: islandHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                left: characterLeft.clamp(0.0, islandWidth - characterWidth),
                top: characterTop.clamp(
                  -characterHeight * 0.2,
                  islandHeight,
                ),
                width: characterWidth,
                height: characterHeight,
                child: CharacterLayer(
                  child: SafeAssetImage(
                    assetPath: characterPath,
                    label: characterLabel,
                    width: characterWidth,
                    height: characterHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
