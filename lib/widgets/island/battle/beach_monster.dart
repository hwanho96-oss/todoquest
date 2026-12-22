import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';
import '../sprite_sheet_frame.dart';
import 'beach_monster_spec.dart';
import 'monster_hp_bar.dart';
import 'purify_particles.dart';

/// Current beach monster, its shadow, HP bar, hit reaction, and purification.
class BeachMonster extends StatefulWidget {
  const BeachMonster({super.key, required this.scale});

  final int scale;

  @override
  State<BeachMonster> createState() => _BeachMonsterState();
}

class _BeachMonsterState extends State<BeachMonster>
    with TickerProviderStateMixin {
  late final Ticker _idleTicker;
  late final AnimationController _hit;
  late final AnimationController _purify;
  Duration _idleElapsed = Duration.zero;
  Duration _lastTick = Duration.zero;
  Duration _hitStopLeft = Duration.zero;
  int _seenHit = 0;
  int _seenPurify = 0;
  int _shownWave = 0;
  bool _bound = false;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    if (!_bound) {
      _bound = true;
      _seenHit = state.battleHitSerial;
      _seenPurify = state.purifySerial;
      _shownWave = state.beachWave;
    }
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
    setState(() => _idleElapsed += delta);
  }

  void _afterBuild(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
  }

  void _sync(AppState state) {
    if (state.battleHitSerial != _seenHit) {
      _seenHit = state.battleHitSerial;
      _hitStopLeft = AppDurations.monsterHitStop;
      _afterBuild(() => _hit.forward(from: 0));
    }
    if (state.purifySerial != _seenPurify) {
      _seenPurify = state.purifySerial;
      _afterBuild(() => _purify.forward(from: 0));
    }
    if (!state.isPurifying && !_purify.isAnimating) {
      _shownWave = state.beachWave;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _sync(state);
    final wave = state.isPurifying ? _shownWave : state.beachWave;
    if (!state.isPurifying) _shownWave = wave;
    final spec = BeachMonsterSpec.forWave(wave);
    final scale = widget.scale;
    final frameMs = spec.frameDuration.inMilliseconds;
    final frame = (_idleElapsed.inMilliseconds ~/ frameMs) % spec.frameCount;
    final origin = spec.origin;

    return AnimatedBuilder(
      animation: Listenable.merge([_hit, _purify]),
      builder: (context, _) {
        final purifying = state.isPurifying || _purify.isAnimating;
        final purifyT = purifying ? _purify.value : 0.0;
        final hitT = _hit.isAnimating ? _hit.value : 1.0;
        final hitMs = hitT * AppDurations.monsterKnockback.inMilliseconds;
        final flash =
            _hit.isAnimating &&
            hitMs < AppDurations.monsterHitFlash.inMilliseconds;
        final knock = _hit.isAnimating && hitT < 0.5
            ? AppSpacing.monsterKnockbackDistance
            : 0;
        final opacity = purifying ? (1 - purifyT).clamp(0.0, 1.0) : 1.0;
        final left = (origin.dx + knock) * scale;
        final top = origin.dy * scale;
        final labelTop =
            (origin.dy +
                spec.topRow -
                AppSpacing.monsterHpBarGap -
                AppSpacing.monsterHpBarHeight -
                AppSpacing.monsterHpBarBorder * 2 -
                AppSpacing.monsterNameGap -
                AppSpacing.monsterNameHeight) *
            scale;
        final labelLeft =
            (spec.foot.dx - AppSpacing.monsterLabelWidth / 2) * scale;
        final shadowTop =
            (spec.foot.dy -
                spec.shadowHeight / AppSpacing.spriteCenterDivisor) *
            scale;
        final shadowLeft =
            (spec.foot.dx - spec.shadowWidth / AppSpacing.spriteCenterDivisor) *
            scale;

        Widget sprite = SpriteSheetFrame(
          assetPath: spec.sheet,
          frame: frame,
          frameCount: spec.frameCount,
          frameWidth: spec.frameWidth,
          frameHeight: spec.frameHeight,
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

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              key: ValueKey('monster-shadow:${spec.shadow}'),
              left: shadowLeft.roundToDouble(),
              top: shadowTop.roundToDouble(),
              width: (spec.shadowWidth * scale).toDouble(),
              height: (spec.shadowHeight * scale).toDouble(),
              child: Opacity(
                opacity: opacity,
                child: Image.asset(
                  spec.shadow,
                  filterQuality: FilterQuality.none,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Positioned(
              key: ValueKey('beach-monster:${spec.sheet}'),
              left: left.roundToDouble(),
              top: top.roundToDouble(),
              width: (spec.frameWidth * scale).toDouble(),
              height: (spec.frameHeight * scale).toDouble(),
              child: Opacity(opacity: opacity, child: sprite),
            ),
            if (!purifying)
              Positioned(
                left: labelLeft,
                top: labelTop,
                width: (AppSpacing.monsterLabelWidth * scale).toDouble(),
                child: MonsterHpBar(
                  monsterId: spec.wave == 2
                      ? 'monkey'
                      : spec.wave == 1
                      ? 'monkey_sidekick'
                      : 'i1_skeleton',
                  isBoss: spec.isBoss,
                  hp: state.beachHp,
                  maxHp: state.beachMaxHp,
                  scale: scale,
                ),
              ),
            if (purifying)
              Positioned.fill(
                child: IgnorePointer(
                  child: PurifyParticles(
                    progress: purifyT,
                    scale: scale,
                    origin: origin,
                    width: spec.frameWidth,
                    height: spec.frameHeight,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
