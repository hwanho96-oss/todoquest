import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'character_layer.dart';
import 'name_tag.dart';
import 'party_bounce.dart';
import 'safe_asset_image.dart';
import 'speech_bubble.dart';

/// Party of three characters with name tags and feedback speech bubbles.
///
/// Each character is its own sprite; name tag + bubble ride with that
/// character's jump. Human lines share one combined bubble on Hwano.
class PartyCharacterGroup extends StatefulWidget {
  const PartyCharacterGroup({
    super.key,
    required this.position,
    required this.width,
    required this.height,
    required this.nameSeonghi,
    required this.nameHwano,
    required this.nameBeobaek,
    required this.taskCompletedTick,
    this.ignorePointers = false,
  });

  /// Top-left of the party box in the parent [Stack].
  final Offset position;

  final double width;
  final double height;

  final String nameSeonghi;
  final String nameHwano;
  final String nameBeobaek;

  /// Bumped by [AppState] only on incomplete → complete.
  final int taskCompletedTick;

  /// When true, gestures pass through (e.g. island swipe in selection mode).
  final bool ignorePointers;

  @override
  State<PartyCharacterGroup> createState() => _PartyCharacterGroupState();
}

class _PartyCharacterGroupState extends State<PartyCharacterGroup>
    with TickerProviderStateMixin {
  late final AnimationController _jumpSeonghi;
  late final AnimationController _jumpHwano;
  late final AnimationController _jumpBeobaek;

  List<String> _humanLines = const [];
  String _catLine = '';
  bool _showHuman = false;
  bool _showCat = false;
  double _humanOpacity = 0;
  double _catOpacity = 0;
  Timer? _hideTimer;

  /// How many bounce sets the active jump controllers cover (1 = one set).
  int _bounceRepeats = AppDurations.partyBounceRepeatOnWelcome;

  @override
  void initState() {
    super.initState();
    _jumpSeonghi = _createJumpController();
    _jumpHwano = _createJumpController();
    _jumpBeobaek = _createJumpController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final welcome = context.read<AppState>().consumeWelcomeBubble();
      if (welcome) {
        final l10n = AppLocalizations.of(context);
        _presentBubbles(
          humanLines: [
            l10n.speechWelcomeSeonghi,
            l10n.speechWelcomeHwano,
          ],
          catLine: null,
          jumpHumans: true,
          jumpCat: false,
          bounceRepeats: AppDurations.partyBounceRepeatOnWelcome,
        );
      }
    });
  }

  AnimationController _createJumpController() {
    return AnimationController(
      vsync: this,
      duration: AppDurations.partyBounceDuration,
      animationBehavior: AnimationBehavior.preserve,
    );
  }

  @override
  void didUpdateWidget(PartyCharacterGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.taskCompletedTick != oldWidget.taskCompletedTick &&
        widget.taskCompletedTick > 0) {
      final l10n = AppLocalizations.of(context);
      _presentBubbles(
        humanLines: [
          l10n.speechSeonghiEncourage,
          l10n.speechHwanoEncourage,
        ],
        catLine: l10n.speechBeobaekMeow,
        jumpHumans: true,
        jumpCat: true,
        bounceRepeats: AppDurations.partyBounceRepeatOnComplete,
      );
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _jumpSeonghi.dispose();
    _jumpHwano.dispose();
    _jumpBeobaek.dispose();
    super.dispose();
  }

  void _presentBubbles({
    required List<String> humanLines,
    required String? catLine,
    required bool jumpHumans,
    required bool jumpCat,
    required int bounceRepeats,
  }) {
    _hideTimer?.cancel();
    final repeats = bounceRepeats < 1 ? 1 : bounceRepeats;
    final jumpDuration = AppDurations.partyBounceDuration * repeats +
        AppDurations.partyBounceRestDuration * (repeats - 1);
    setState(() {
      _humanLines = humanLines;
      _catLine = catLine ?? '';
      _showHuman = humanLines.isNotEmpty;
      _showCat = catLine != null && catLine.isNotEmpty;
      _humanOpacity = 1;
      _catOpacity = _showCat ? 1 : 0;
      _bounceRepeats = repeats;
    });

    if (jumpHumans) {
      _jumpSeonghi.duration = jumpDuration;
      _jumpHwano.duration = jumpDuration;
      _jumpSeonghi.forward(from: 0);
      _jumpHwano.forward(from: 0);
    }
    if (jumpCat) {
      _jumpBeobaek.duration = jumpDuration;
      _jumpBeobaek.forward(from: 0);
    }

    _hideTimer = Timer(AppDurations.speechBubbleVisibleDuration, () {
      if (!mounted) return;
      setState(() {
        _humanOpacity = 0;
        _catOpacity = 0;
      });
    });
  }

  /// Maps controller 0…1 across [_bounceRepeats] sets (with landed rests
  /// between them) onto one-set 0…1.
  ///
  /// Rests return 1.0, which lands at offset 0 ([partyBounceOffset] at 1).
  double _bounceSetT(double controllerValue) {
    final repeats = _bounceRepeats;
    if (repeats <= 1) return controllerValue;
    final setMs = AppDurations.partyBounceDuration.inMilliseconds;
    final restMs = AppDurations.partyBounceRestDuration.inMilliseconds;
    final totalMs = setMs * repeats + restMs * (repeats - 1);
    if (setMs <= 0 || totalMs <= 0) return 1.0;
    final elapsed = controllerValue.clamp(0.0, 1.0) * totalMs;
    final cycleMs = setMs + restMs;
    final index = (elapsed / cycleMs).floor();
    if (index >= repeats) return 1.0;
    final local = elapsed - index * cycleMs;
    if (local >= setMs) return 1.0;
    return local / setMs;
  }

  @override
  Widget build(BuildContext context) {
    final jumpPx = widget.height * AppSpacing.partyJumpHeightFactor;
    final headGap = widget.height * AppSpacing.partyNameTagHeadGapFactor;
    final bubbleGap = widget.height * AppSpacing.partyBubbleNameGapFactor;
    final scale = widget.height / AppSpacing.partyBoxDesignHeight;

    return Positioned(
      left: widget.position.dx,
      top: widget.position.dy,
      width: widget.width,
      height: widget.height,
      child: IgnorePointer(
        ignoring: widget.ignorePointers,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
          // Sprites + name tags first (draw order unchanged).
          _characterSlot(
            centerX: AppSpacing.partySeonghiCenterX,
            widthFactor: AppSpacing.partySeonghiWidthFactor,
            heightFactor: AppSpacing.partySeonghiHeightFactor,
            characterId: 'seonghi',
            name: widget.nameSeonghi,
            nameTagWidthFactor: AppSpacing.partyNameTag1WidthFactor,
            nameTagHeightFactor: AppSpacing.partyNameTag1HeightFactor,
            jump: _jumpSeonghi,
            jumpPx: jumpPx,
            headGap: headGap,
          ),
          _characterSlot(
            centerX: AppSpacing.partyBeobaekCenterX,
            widthFactor: AppSpacing.partyBeobaekWidthFactor,
            heightFactor: AppSpacing.partyBeobaekHeightFactor,
            characterId: 'cat_beobaek',
            name: widget.nameBeobaek,
            nameTagWidthFactor: AppSpacing.partyNameTag2WidthFactor,
            nameTagHeightFactor: AppSpacing.partyNameTag2HeightFactor,
            jump: _jumpBeobaek,
            jumpPx: jumpPx,
            headGap: headGap,
          ),
          _characterSlot(
            centerX: AppSpacing.partyHwanoCenterX,
            widthFactor: AppSpacing.partyHwanoWidthFactor,
            heightFactor: AppSpacing.partyHwanoHeightFactor,
            characterId: 'hwano',
            name: widget.nameHwano,
            nameTagWidthFactor: AppSpacing.partyNameTag3WidthFactor,
            nameTagHeightFactor: AppSpacing.partyNameTag3HeightFactor,
            jump: _jumpHwano,
            jumpPx: jumpPx,
            headGap: headGap,
          ),
          // Bubbles above every character; cat then combined human.
          if (_showCat)
            _bubbleSlot(
              centerX: AppSpacing.partyBeobaekCenterX,
              widthFactor: AppSpacing.partyBeobaekWidthFactor,
              heightFactor: AppSpacing.partyBeobaekHeightFactor,
              jump: _jumpBeobaek,
              jumpPx: jumpPx,
              bubble: _catBubble(scale: scale, bubbleGap: bubbleGap),
            ),
          if (_showHuman)
            _bubbleSlot(
              centerX: AppSpacing.partyHwanoCenterX,
              widthFactor: AppSpacing.partyHwanoWidthFactor,
              heightFactor: AppSpacing.partyHwanoHeightFactor,
              jump: _jumpHwano,
              jumpPx: jumpPx,
              bubble: _humanBubble(scale: scale, bubbleGap: bubbleGap),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _humanBubble({required double scale, required double bubbleGap}) {
    if (_humanLines.isEmpty) return null;
    final maxW =
        widget.width * AppSpacing.partyCombinedBubbleMaxWidthFactor;
    final nameTagW = widget.width * AppSpacing.partyNameTag3WidthFactor;
    final nameTagH = widget.height * AppSpacing.partyNameTag3HeightFactor;
    final boxW = widget.width * AppSpacing.partyHwanoWidthFactor;

    return _BubbleAboveNameTag(
      nameTagWidth: nameTagW,
      nameTagHeight: nameTagH,
      characterBoxWidth: boxW,
      headGap: widget.height * AppSpacing.partyNameTagHeadGapFactor,
      bubbleGap: bubbleGap,
      scale: scale,
      opacity: _humanOpacity,
      child: SpeechBubble(
        lines: _humanLines,
        maxWidth: maxW,
        scale: scale,
      ),
    );
  }

  Widget? _catBubble({required double scale, required double bubbleGap}) {
    if (_catLine.isEmpty) return null;
    final maxW = widget.width * AppSpacing.partyCatBubbleMaxWidthFactor;
    final nameTagW = widget.width * AppSpacing.partyNameTag2WidthFactor;
    final nameTagH = widget.height * AppSpacing.partyNameTag2HeightFactor;
    final boxW = widget.width * AppSpacing.partyBeobaekWidthFactor;

    return _BubbleAboveNameTag(
      nameTagWidth: nameTagW,
      nameTagHeight: nameTagH,
      characterBoxWidth: boxW,
      headGap: widget.height * AppSpacing.partyNameTagHeadGapFactor,
      bubbleGap: bubbleGap,
      scale: scale,
      opacity: _catOpacity,
      child: SpeechBubble(
        lines: [_catLine],
        maxWidth: maxW,
        scale: scale,
      ),
    );
  }

  /// Party-box slot that only hosts a bubble, sharing the character's jump.
  ///
  /// [left]/[top] match the character sprite slot so [_BubbleAboveNameTag]
  /// math stays relative to the character box.
  Widget _bubbleSlot({
    required double centerX,
    required double widthFactor,
    required double heightFactor,
    required AnimationController jump,
    required double jumpPx,
    required Widget? bubble,
  }) {
    if (bubble == null) return const SizedBox.shrink();

    final boxW = widget.width * widthFactor;
    final boxH = widget.height * heightFactor;
    final left = widget.width * centerX - boxW / 2;
    final top = widget.height * AppSpacing.partyFeetY - boxH;

    return Positioned(
      left: left,
      top: top,
      width: boxW,
      height: boxH,
      child: AnimatedBuilder(
        animation: jump,
        builder: (context, child) {
          final t = _bounceSetT(jump.value);
          return Transform.translate(
            offset: Offset(0, partyBounceOffset(t) * jumpPx),
            child: child,
          );
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [bubble],
        ),
      ),
    );
  }

  Widget _characterSlot({
    required double centerX,
    required double widthFactor,
    required double heightFactor,
    required String characterId,
    required String name,
    required double nameTagWidthFactor,
    required double nameTagHeightFactor,
    required AnimationController jump,
    required double jumpPx,
    required double headGap,
  }) {
    final boxW = widget.width * widthFactor;
    final boxH = widget.height * heightFactor;
    final left = widget.width * centerX - boxW / 2;
    final top = widget.height * AppSpacing.partyFeetY - boxH;
    final nameTagW = widget.width * nameTagWidthFactor;
    final nameTagH = widget.height * nameTagHeightFactor;

    return Positioned(
      left: left,
      top: top,
      width: boxW,
      height: boxH,
      child: AnimatedBuilder(
        animation: jump,
        builder: (context, child) {
          final t = _bounceSetT(jump.value);
          final squashAmt = partyBounceSquashAt(t);
          final squash = AppSpacing.partyBounceSquash * squashAmt;
          final scaleY = 1 - squash;
          final scaleX = 1 + squash * 0.5;
          return Transform.translate(
            offset: Offset(0, partyBounceOffset(t) * jumpPx),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Transform.scale(
                    scaleX: scaleX,
                    scaleY: scaleY,
                    alignment: Alignment.bottomCenter,
                    child: CharacterLayer(
                      child: SafeAssetImage(
                        assetPath: ArtAssets.character(characterId),
                        label: characterId,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        width: boxW,
                        height: boxH,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: (boxW - nameTagW) / 2,
                  top: -headGap - nameTagH,
                  width: nameTagW,
                  height: nameTagH,
                  child: IgnorePointer(
                    child: NameTag(label: name),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Positions [child] so its left-bottom tail tip sits just above the name tag
/// right end (tail tip X = [AppSpacing.speechBubbleTailTipX] × scale of child).
class _BubbleAboveNameTag extends StatelessWidget {
  const _BubbleAboveNameTag({
    required this.nameTagWidth,
    required this.nameTagHeight,
    required this.characterBoxWidth,
    required this.headGap,
    required this.bubbleGap,
    required this.scale,
    required this.opacity,
    required this.child,
  });

  final double nameTagWidth;
  final double nameTagHeight;
  final double characterBoxWidth;
  final double headGap;
  final double bubbleGap;
  final double scale;
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final nameTagLeft = (characterBoxWidth - nameTagWidth) / 2;
    final nameTagRight = nameTagLeft + nameTagWidth;
    final nameTagTop = -headGap - nameTagHeight;
    final appear = opacity == 1;
    final tailX = AppSpacing.speechBubbleTailTipX * scale;

    return Positioned(
      left: nameTagRight - tailX,
      top: nameTagTop - bubbleGap,
      child: FractionalTranslation(
        translation: const Offset(0, -1),
        child: IgnorePointer(
          ignoring: opacity == 0,
          child: AnimatedOpacity(
            opacity: opacity,
            duration: appear
                ? AppDurations.speechBubbleAppearDuration
                : AppDurations.speechBubbleFadeDuration,
            curve: Curves.easeOut,
            child: child,
          ),
        ),
      ),
    );
  }
}
