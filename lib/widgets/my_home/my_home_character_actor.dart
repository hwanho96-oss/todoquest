import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/my_home_furniture.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../shop/shop_character_slot.dart';
import 'my_home_carry_sway.dart';
import 'my_home_character_controller.dart';
import 'my_home_room_geometry.dart';

/// My Home character with facing, a step bounce, and an interaction bubble.
///
/// The character art is isolated in [_CharacterArt] so a walking sheet can
/// replace the idle slot later.
class MyHomeCharacterActor extends StatefulWidget {
  const MyHomeCharacterActor({
    super.key,
    required this.controller,
    required this.room,
    required this.dragCoords,
  });

  final MyHomeCharacterController controller;
  final MyHomeRoomGeometry room;

  /// Converts a global pointer position into world floor coordinates.
  final ({double u, double v}) Function(Offset globalPosition) dragCoords;

  @override
  State<MyHomeCharacterActor> createState() => _MyHomeCharacterActorState();
}

class _MyHomeCharacterActorState extends State<MyHomeCharacterActor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: AppDurations.myHomeStepBounce,
  );

  ({double u, double v})? _grabCoords;
  double _grabU = 0;
  double _grabV = 0;
  double _horizontalDelta = 0;
  double _lastGlobalX = 0;
  int _movementId = 0;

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
    if (widget.controller.isMoving && !widget.controller.isCarried) {
      if (!_bounce.isAnimating) _bounce.repeat();
    } else if (_bounce.isAnimating || _bounce.value != 0) {
      _bounce.stop();
      _bounce.value = 0;
    }
  }

  void _startCarry(LongPressStartDetails details) {
    _grabCoords = widget.dragCoords(details.globalPosition);
    _grabU = widget.controller.u;
    _grabV = widget.controller.v;
    _lastGlobalX = details.globalPosition.dx;
    _horizontalDelta = 0;
    widget.controller.startCarry();
  }

  void _moveCarry(LongPressMoveUpdateDetails details) {
    final grab = _grabCoords;
    if (grab == null || !widget.controller.isCarried) return;
    final current = widget.dragCoords(details.globalPosition);
    final dx = details.globalPosition.dx - _lastGlobalX;
    _lastGlobalX = details.globalPosition.dx;
    setState(() {
      _horizontalDelta = dx;
      _movementId++;
    });
    widget.controller.updateCarry(
      _grabU + (current.u - grab.u),
      _grabV + (current.v - grab.v),
    );
  }

  void _endCarry() {
    _grabCoords = null;
    if (_horizontalDelta != 0) setState(() => _horizontalDelta = 0);
    if (widget.controller.isCarried) widget.controller.endCarry();
  }

  void _onPointerReleased(PointerEvent event) {
    if (widget.controller.isCarried) _endCarry();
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

    return Listener(
      onPointerUp: _onPointerReleased,
      onPointerCancel: _onPointerReleased,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.tapCharacter,
        onLongPressStart: _startCarry,
        onLongPressMoveUpdate: _moveCarry,
        onLongPressEnd: (_) => _endCarry(),
        onLongPressCancel: _endCarry,
        onLongPressUp: _endCarry,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              child: MyHomeCarrySway(
                carried: controller.isCarried,
                horizontalDelta: _horizontalDelta,
                movementId: _movementId,
                groundShadowBuilder: (lift) => MyHomeGroundShadow(lift: lift),
                child: AnimatedBuilder(
                  animation: _bounce,
                  builder: (context, child) {
                    final hop =
                        -AppSpacing.myHomeStepBounceHeight *
                        math.sin(_bounce.value * math.pi).abs();
                    return Transform.translate(
                      offset: Offset(0, controller.isCarried ? 0 : hop),
                      child: Transform.flip(
                        flipX: controller.facingLeft,
                        child: child,
                      ),
                    );
                  },
                  child: const IgnorePointer(child: _CharacterArt()),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top:
                  -AppSpacing.myHomeBubbleLift -
                  (controller.isCarried ? AppSpacing.myHomeCarryLift : 0),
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
        ),
      ),
    );
  }

  String? _localizedBubble(AppLocalizations l10n, String? bubble) {
    if (bubble == null) return null;
    switch (bubble) {
      case 'myHomeTapLine1':
        return l10n.myHomeTapLine1;
      case 'myHomeTapLine2':
        return l10n.myHomeTapLine2;
      case 'myHomeTapLine3':
        return l10n.myHomeTapLine3;
      case 'myHomeTapLine4':
        return l10n.myHomeTapLine4;
      case 'myHomeTapLine5':
        return l10n.myHomeTapLine5;
      case 'myHomeTapLine6':
        return l10n.myHomeTapLine6;
      case MyHomeCharacterCarry.carryLineKey:
        return l10n.myHomeCarryLine;
    }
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
  Widget build(BuildContext context) =>
      const ShopCharacterSlot(showShadow: false);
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
