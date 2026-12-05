import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'chapter_pill.dart';
import 'island_layer.dart';
import 'party_character_group.dart';
import 'safe_asset_image.dart';

/// Middle home scene: sky + island + party + chapter pill.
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

  /// Kept for API compatibility; home scene always draws the party sprites.
  final String characterId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final backgroundPath =
        palette.imageAsset ?? ArtAssets.background(backgroundId);
    final islandPath = ArtAssets.island(islandId);
    final taskCompletedTick = context.select<AppState, int>(
      (state) => state.taskCompletedTick,
    );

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

          final partyPosition = Offset(
            lx(AppSpacing.partyLeftFactor),
            ly(AppSpacing.partyTopSafeFactor),
          );
          final partyWidth = lw(AppSpacing.partyWidthFactor);
          final partyHeight = lh(AppSpacing.partyHeightSafeFactor);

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
              PartyCharacterGroup(
                position: partyPosition,
                width: partyWidth,
                height: partyHeight,
                nameSeonghi: l10n.characterTagSeonghi,
                nameHwano: l10n.characterTagHwano,
                nameBeobaek: l10n.characterTagBeobaek,
                taskCompletedTick: taskCompletedTick,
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
            ],
          );
        },
      ),
    );
  }
}
