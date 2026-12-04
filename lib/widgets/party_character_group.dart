import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'character_layer.dart';
import 'name_tag.dart';
import 'safe_asset_image.dart';
import 'speech_bubble.dart';

/// Party sprite with speech bubbles and name tags locked to each character.
///
/// Anchors are fractions of the party box (image space). Move [position] to
/// slide the whole group later; overlays stay attached.
class PartyCharacterGroup extends StatelessWidget {
  const PartyCharacterGroup({
    super.key,
    required this.position,
    required this.width,
    required this.height,
    required this.nameSeonghi,
    required this.nameHwano,
    required this.nameBeobaek,
    required this.speechHwano,
    required this.speechBeobaek,
  });

  /// Top-left of the party box in the parent [Stack].
  final Offset position;

  final double width;
  final double height;

  final String nameSeonghi;
  final String nameHwano;
  final String nameBeobaek;
  final String speechHwano;
  final String speechBeobaek;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CharacterLayer(
            child: SafeAssetImage(
              assetPath: ArtAssets.partyCharacterPath,
              label: ArtAssets.defaultCharacterId,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              width: width,
              height: height,
            ),
          ),
          _anchored(
            x: AppSpacing.partyBubble3X,
            y: AppSpacing.partyBubble3Y,
            translation: const Offset(-0.5, -1),
            child: SpeechBubble(
              text: speechHwano,
              width: width * AppSpacing.partyBubble3WidthFactor,
              height: height * AppSpacing.partyBubble3HeightFactor,
            ),
          ),
          _anchored(
            x: AppSpacing.partyBubble2X,
            y: AppSpacing.partyBubble2Y,
            translation: const Offset(-0.5, -1),
            child: SpeechBubble(
              text: speechBeobaek,
              width: width * AppSpacing.partyBubble2WidthFactor,
              height: height * AppSpacing.partyBubble2HeightFactor,
            ),
          ),
          _anchored(
            x: AppSpacing.partyNameTag1X,
            y: AppSpacing.partyNameTag1Y,
            translation: const Offset(-0.5, 0),
            child: SizedBox(
              width: width * AppSpacing.partyNameTag1WidthFactor,
              height: height * AppSpacing.partyNameTag1HeightFactor,
              child: NameTag(label: nameSeonghi),
            ),
          ),
          _anchored(
            x: AppSpacing.partyNameTag2X,
            y: AppSpacing.partyNameTag2Y,
            translation: const Offset(-0.5, 0),
            child: SizedBox(
              width: width * AppSpacing.partyNameTag2WidthFactor,
              height: height * AppSpacing.partyNameTag2HeightFactor,
              child: NameTag(label: nameBeobaek),
            ),
          ),
          _anchored(
            x: AppSpacing.partyNameTag3X,
            y: AppSpacing.partyNameTag3Y,
            translation: const Offset(-0.5, 0),
            child: SizedBox(
              width: width * AppSpacing.partyNameTag3WidthFactor,
              height: height * AppSpacing.partyNameTag3HeightFactor,
              child: NameTag(label: nameHwano),
            ),
          ),
        ],
      ),
    );
  }

  Widget _anchored({
    required double x,
    required double y,
    required Offset translation,
    required Widget child,
  }) {
    return Positioned(
      left: width * x,
      top: height * y,
      child: FractionalTranslation(
        translation: translation,
        child: child,
      ),
    );
  }
}
