import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'chapter_pill.dart';
import 'character_layer.dart';
import 'island_layer.dart';
import 'name_tag.dart';
import 'safe_asset_image.dart';
import 'speech_bubble.dart';

/// Middle home scene: sky + island + party + chapter / name tags / bubbles.
///
/// Cyan frame Y includes a 54px status bar; this widget lives inside
/// [SafeArea], so vertical placement uses (cyanY − 54) / 820 factors.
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

  /// Kept for API compatibility; home scene always draws the party sprite.
  final String characterId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final backgroundPath =
        palette.imageAsset ?? ArtAssets.background(backgroundId);
    final islandPath = ArtAssets.island(islandId);

    return ColoredBox(
      color: palette.screenBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          double lx(double factor) => w * factor;
          double ly(double safeTopFactor) => h * safeTopFactor;
          double lw(double factor) => w * factor;
          double lh(double safeHeightFactor) => h * safeHeightFactor;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              SafeAssetImage(
                assetPath: backgroundPath,
                label: backgroundId,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Positioned(
                left: lx(AppSpacing.islandGroupLeftFactor),
                top: ly(AppSpacing.islandGroupTopSafeFactor),
                width: lw(AppSpacing.islandGroupWidthFactor),
                height: lh(AppSpacing.islandGroupHeightSafeFactor),
                child: IslandLayer(
                  child: SafeAssetImage(
                    assetPath: islandPath,
                    label: islandId,
                    fit: BoxFit.contain,
                    width: lw(AppSpacing.islandGroupWidthFactor),
                    height: lh(AppSpacing.islandGroupHeightSafeFactor),
                  ),
                ),
              ),
              Positioned(
                left: lx(AppSpacing.partyLeftFactor),
                top: ly(AppSpacing.partyTopSafeFactor),
                width: lw(AppSpacing.partyWidthFactor),
                height: lh(AppSpacing.partyHeightSafeFactor),
                child: CharacterLayer(
                  child: SafeAssetImage(
                    assetPath: ArtAssets.partyCharacterPath,
                    label: ArtAssets.defaultCharacterId,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    width: lw(AppSpacing.partyWidthFactor),
                    height: lh(AppSpacing.partyHeightSafeFactor),
                  ),
                ),
              ),
              Positioned(
                left: lx(AppSpacing.chapterLeftFactor),
                top: ly(AppSpacing.chapterTopSafeFactor),
                width: lw(AppSpacing.chapterWidthFactor),
                height: lh(AppSpacing.chapterHeightSafeFactor),
                child: ChapterPill(
                  title: l10n.chapterTitle(1),
                  subtitle: l10n.chapterEpisodeSub(1, 6),
                ),
              ),
              Positioned(
                left: lx(AppSpacing.nameTagHwanoLeftFactor),
                top: ly(AppSpacing.nameTagHwanoTopSafeFactor),
                width: lw(AppSpacing.nameTagHwanoWidthFactor),
                height: lh(AppSpacing.nameTagHwanoHeightSafeFactor),
                child: NameTag(label: l10n.characterTagHwano),
              ),
              Positioned(
                left: lx(AppSpacing.nameTagSeonghiLeftFactor),
                top: ly(AppSpacing.nameTagSeonghiTopSafeFactor),
                width: lw(AppSpacing.nameTagSeonghiWidthFactor),
                height: lh(AppSpacing.nameTagSeonghiHeightSafeFactor),
                child: NameTag(label: l10n.characterTagSeonghi),
              ),
              Positioned(
                left: lx(AppSpacing.nameTagBeobaekLeftFactor),
                top: ly(AppSpacing.nameTagBeobaekTopSafeFactor),
                width: lw(AppSpacing.nameTagBeobaekWidthFactor),
                height: lh(AppSpacing.nameTagBeobaekHeightSafeFactor),
                child: NameTag(label: l10n.characterTagBeobaek),
              ),
              Positioned(
                left: lx(AppSpacing.speechHwanoLeftFactor),
                top: ly(AppSpacing.speechHwanoTopSafeFactor),
                width: lw(AppSpacing.speechHwanoWidthFactor),
                height: lh(AppSpacing.speechHwanoHeightSafeFactor),
                child: SpeechBubble(
                  text: l10n.speechHwanoEncourage,
                  width: lw(AppSpacing.speechHwanoWidthFactor),
                  height: lh(AppSpacing.speechHwanoHeightSafeFactor),
                ),
              ),
              Positioned(
                left: lx(AppSpacing.speechBeobaekLeftFactor),
                top: ly(AppSpacing.speechBeobaekTopSafeFactor),
                width: lw(AppSpacing.speechBeobaekWidthFactor),
                height: lh(AppSpacing.speechBeobaekHeightSafeFactor),
                child: SpeechBubble(
                  text: l10n.speechBeobaekMeow,
                  width: lw(AppSpacing.speechBeobaekWidthFactor),
                  height: lh(AppSpacing.speechBeobaekHeightSafeFactor),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
