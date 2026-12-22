import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../shop/shop_character_slot.dart';
import 'my_home_character_controller.dart';

/// My Home character with facing, a step bounce, and an interaction bubble.
///
/// The character art is isolated in [_CharacterArt] so a walking sheet can
/// replace the idle slot later.
class MyHomeCharacterActor extends StatefulWidget {
  const MyHomeCharacterActor({super.key, required this.controller});

  final MyHomeCharacterController controller;

  @override
  State<MyHomeCharacterActor> createState() => _MyHomeCharacterActorState();
}

class _MyHomeCharacterActorState extends State<MyHomeCharacterActor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: AppDurations.myHomeStepBounce,
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncBounce);
    _syncBounce();
  }

  @override
  void didUpdateWidget(MyHomeCharacterActor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncBounce);
      widget.controller.addListener(_syncBounce);
      _syncBounce();
    }
  }

  void _syncBounce() {
    if (widget.controller.isMoving) {
      if (!_bounce.isAnimating) _bounce.repeat();
    } else if (_bounce.isAnimating || _bounce.value != 0) {
      _bounce.stop();
      _bounce.value = 0;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncBounce);
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final l10n = AppLocalizations.of(context);
    final bubble = _localizedBubble(l10n, controller.interactionBubble);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _bounce,
            builder: (context, child) {
              final hop =
                  -AppSpacing.myHomeStepBounceHeight *
                  math.sin(_bounce.value * math.pi).abs();
              return Transform.translate(
                offset: Offset(0, hop),
                child: Transform.flip(
                  flipX: controller.facingLeft,
                  child: child,
                ),
              );
            },
            child: const IgnorePointer(child: _CharacterArt()),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: -AppSpacing.myHomeBubbleLift,
          height: AppSpacing.myHomeBubbleLift,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: bubble == null ? 0 : 1,
              duration: AppDurations.myHomeBubbleFade,
              curve: AppDurations.myHomeDrawerCurve,
              child: AnimatedScale(
                scale: bubble == null ? 0.8 : 1,
                duration: AppDurations.myHomeBubbleFade,
                curve: AppDurations.myHomeDrawerCurve,
                child: OverflowBox(
                  maxWidth: double.infinity,
                  child: _Bubble(text: bubble ?? ''),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String? _localizedBubble(AppLocalizations l10n, String? bubble) {
    if (bubble == null) return null;
    if (bubble ==
        MyHomeCharacterController.bubbleFor(MyHomeFurniture.chairId)) {
      return l10n.myHomeBubbleChair;
    }
    if (bubble == MyHomeCharacterController.bubbleFor(MyHomeFurniture.sofaId)) {
      return l10n.myHomeBubbleSofa;
    }
    if (bubble == MyHomeCharacterController.bubbleFor(MyHomeFurniture.tvId)) {
      return l10n.myHomeBubbleTv;
    }
    if (bubble ==
        MyHomeCharacterController.bubbleFor(MyHomeFurniture.plantId)) {
      return l10n.myHomeBubblePlant;
    }
    return bubble;
  }
}

/// Current character artwork. Replace this with the walking sheet later.
class _CharacterArt extends StatelessWidget {
  const _CharacterArt();

  @override
  Widget build(BuildContext context) => const ShopCharacterSlot();
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.myHomeOverlayButton,
        borderRadius: BorderRadius.circular(AppSpacing.myHomeCardRadius),
        border: Border.all(
          color: AppColors.myHomeOutline,
          width: AppSpacing.myHomeOutlineWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: AppColors.inkPixel),
        ),
      ),
    );
  }
}
