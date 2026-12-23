import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../state/island_episode_roster.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';
import '../sprite_sheet_frame.dart';

/// Which piece of a monster an actor draws, so the layer can sort depth.
enum MonsterActorPart { shadow, body }

/// One monster's shadow or idle body, with the beach hit and purify effects.
///
/// [hitSerial] and [purifySerial] replay the white flash, knockback, hit stop,
/// and purify fade whenever they change. Later per-monster reactions can pass
/// their own values through the same inputs.
class MonsterActor extends StatefulWidget {
  const MonsterActor({
    super.key,
    required this.placement,
    required this.scale,
    required this.part,
    this.hitSerial = 0,
    this.purifySerial = 0,
    this.isHit = false,
    this.isPurifying = false,
    this.reacts = false,
  });

  final MonsterPlacement placement;
  final int scale;
  final MonsterActorPart part;
  final int hitSerial;
  final int purifySerial;
  final bool isHit;
  final bool isPurifying;

  /// Whether hit and purification inputs drive the effects.
  final bool reacts;

  @override
  State<MonsterActor> createState() => _MonsterActorState();
}

class _MonsterActorState extends State<MonsterActor>
    with TickerProviderStateMixin {
  late final Ticker _idleTicker;
  late final AnimationController _hit;
  late final AnimationController _purify;
  Duration _idleElapsed = Duration.zero;
  Duration _lastTick = Duration.zero;
  Duration _hitStopLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    _idleTicker = createTicker(_onIdle)..start();
    _hit = AnimationController(
      vsync: this,
      duration: AppDurations.monsterKnockback,
    );
    _purify = AnimationController(
      vsync: this,
      duration: AppDurations.monsterPurify,
    );
  }

  @override
  void didUpdateWidget(MonsterActor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.reacts) return;
    if (widget.hitSerial != oldWidget.hitSerial ||
        (widget.isHit && !oldWidget.isHit)) {
      _hitStopLeft = AppDurations.monsterHitStop;
      _afterBuild(() => _hit.forward(from: 0));
    }
    if (widget.purifySerial != oldWidget.purifySerial) {
      _afterBuild(() => _purify.forward(from: 0));
    }
  }

  void _afterBuild(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  @override
  void dispose() {
    _idleTicker.dispose();
    _hit.dispose();
    _purify.dispose();
    super.dispose();
  }

  void _onIdle(Duration elapsed) {
    final delta = elapsed >= _lastTick ? elapsed - _lastTick : elapsed;
    _lastTick = elapsed;
    if (_hitStopLeft > Duration.zero) {
      _hitStopLeft -= delta;
      return;
    }
    if (_purify.isAnimating) return;
    if (widget.part == MonsterActorPart.shadow) return;
    final def = widget.placement.def;
    final before =
        (_idleElapsed.inMilliseconds ~/ def.frameMs) % def.frameCount;
    _idleElapsed += delta;
    final frame = (_idleElapsed.inMilliseconds ~/ def.frameMs) % def.frameCount;
    if (frame == before) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.placement.def;
    final foot = widget.placement.foot;
    final scale = widget.scale;
    return AnimatedBuilder(
      animation: Listenable.merge([_hit, _purify]),
      builder: (context, _) {
        final purifying =
            widget.reacts && (widget.isPurifying || _purify.isAnimating);
        final purifyT = purifying ? _purify.value : 0.0;
        final opacity = purifying ? (1 - purifyT).clamp(0.0, 1.0) : 1.0;
        if (widget.part == MonsterActorPart.shadow) {
          final left =
              (foot.dx +
                  def.shadowDx -
                  def.shadowWidth / AppSpacing.spriteCenterDivisor) *
              scale;
          final top =
              (foot.dy - def.shadowHeight / AppSpacing.spriteCenterDivisor) *
              scale;
          return Positioned(
            left: left.roundToDouble(),
            top: top.roundToDouble(),
            width: (def.shadowWidth * scale).toDouble(),
            height: (def.shadowHeight * scale).toDouble(),
            child: Opacity(
              opacity: opacity,
              child: SpriteSheetFrame(
                assetPath: def.shadow,
                frame: 0,
                frameCount: def.shadowFrames,
                frameWidth: def.shadowWidth,
                frameHeight: def.shadowHeight,
                scale: scale,
              ),
            ),
          );
        }
        final frame =
            (_idleElapsed.inMilliseconds ~/ def.frameMs) % def.frameCount;
        final hitT = _hit.isAnimating ? _hit.value : 1.0;
        final hitMs = hitT * AppDurations.monsterKnockback.inMilliseconds;
        final flash =
            widget.reacts &&
            _hit.isAnimating &&
            hitMs < AppDurations.monsterHitFlash.inMilliseconds;
        final knock = _hit.isAnimating && hitT < 0.5
            ? AppSpacing.monsterKnockbackDistance
            : 0;
        final origin = widget.placement.origin;
        Widget sprite = SpriteSheetFrame(
          assetPath: def.sheet,
          frame: frame,
          frameCount: def.frameCount,
          frameWidth: def.frameW,
          frameHeight: def.frameH,
          scale: scale,
        );
        if (flash || purifying) {
          sprite = ColorFiltered(
            colorFilter: ColorFilter.mode(
              AppColors.white.withValues(
                alpha: purifying ? purifyT.clamp(0.0, 1.0) : 1.0,
              ),
              BlendMode.srcATop,
            ),
            child: sprite,
          );
        }
        return Positioned(
          left: ((origin.dx + knock) * scale).roundToDouble(),
          top: (origin.dy * scale).roundToDouble(),
          width: (def.frameW * scale).toDouble(),
          height: (def.frameH * scale).toDouble(),
          child: Opacity(opacity: opacity, child: sprite),
        );
      },
    );
  }
}
