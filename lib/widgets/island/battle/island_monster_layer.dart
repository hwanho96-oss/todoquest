import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../../state/island_episode_roster.dart';
import '../../../theme/app_durations.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/art_assets.dart';
import '../home_hero.dart';
import 'beach_monster_spec.dart';
import 'monster_actor.dart';
import 'monster_hp_bar.dart';
import 'purify_particles.dart';

/// Monster group of the island's current episode, with the hero sorted by feet.
///
/// All monster shadows are drawn first. Bodies, including the hero, follow in
/// ascending foot y; equal feet keep list order, with the hero after monsters.
class IslandMonsterLayer extends StatefulWidget {
  const IslandMonsterLayer({
    super.key,
    required this.islandId,
    required this.scale,
  });

  final String islandId;
  final int scale;

  @override
  State<IslandMonsterLayer> createState() => _IslandMonsterLayerState();
}

class _BodyEntry {
  const _BodyEntry(this.footY, this.order, this.child);

  final double footY;
  final int order;
  final Widget child;
}

class _IslandMonsterLayerState extends State<IslandMonsterLayer> {
  int _shownWave = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final island = ArtAssets.normalizeIslandId(widget.islandId);
    final episode = state.islandEpisode(island);
    final group = IslandEpisodeRoster.group(island, episode);
    final beach = island == ArtAssets.defaultIslandId;
    final scale = widget.scale;
    final heroFoot = AppSpacing.islandHeroFeet[island]!;

    final wave = state.isPurifying ? _shownWave : state.beachWave;
    if (!state.isPurifying) _shownWave = wave;
    final spec = BeachMonsterSpec.forWave(wave);

    final bodies = <_BodyEntry>[];
    for (var slot = 0; slot < group.length; slot++) {
      final placement = group[slot];
      bodies.add(
        _BodyEntry(
          placement.foot.dy,
          slot,
          MonsterActor(
            key: ValueKey('monster:$island:$episode:$slot'),
            placement: placement,
            scale: scale,
            part: MonsterActorPart.body,
            hitSerial: state.battleHitSerial,
            purifySerial: state.purifySerial,
            isPurifying: state.isPurifying,
            reacts: beach,
          ),
        ),
      );
    }
    final heroSize = (AppSpacing.heroFrameSize * scale) * 1.0;
    bodies.add(
      _BodyEntry(
        heroFoot.dy,
        group.length,
        Positioned(
          key: const ValueKey('island-hero'),
          left: (heroFoot.dx - AppSpacing.islandHeroFootInCanvasX) * scale,
          top: (heroFoot.dy - AppSpacing.islandHeroFootInCanvasY) * scale,
          width: heroSize,
          height: heroSize,
          child: HomeHero(scale: scale),
        ),
      ),
    );
    bodies.sort((a, b) {
      final byFoot = a.footY.compareTo(b.footY);
      return byFoot != 0 ? byFoot : a.order.compareTo(b.order);
    });

    final representative = group.firstWhere(
      (placement) => placement.representative,
      orElse: () => group.last,
    );
    final origin = representative.origin;
    final purifying = state.isPurifying;
    final labelTop =
        (origin.dy -
            AppSpacing.monsterHpBarGap -
            AppSpacing.monsterHpBarHeight -
            AppSpacing.monsterHpBarBorder * 2 -
            AppSpacing.monsterNameGap -
            AppSpacing.monsterNameHeight) *
        scale;
    final labelLeft =
        (representative.foot.dx - AppSpacing.monsterLabelWidth / 2) * scale;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var slot = 0; slot < group.length; slot++)
          MonsterActor(
            key: ValueKey('monster-shadow:$island:$episode:$slot'),
            placement: group[slot],
            scale: scale,
            part: MonsterActorPart.shadow,
            purifySerial: state.purifySerial,
            isPurifying: state.isPurifying,
            reacts: beach,
          ),
        for (final body in bodies) body.child,
        if (beach && !purifying)
          Positioned(
            left: labelLeft,
            top: labelTop,
            width: (AppSpacing.monsterLabelWidth * scale).toDouble(),
            child: MonsterHpBar(
              spec: spec,
              hp: state.beachHp,
              maxHp: state.beachMaxHp,
              scale: scale,
            ),
          ),
        if (beach && purifying)
          for (var slot = 0; slot < group.length; slot++)
            Positioned.fill(
              child: IgnorePointer(
                child: _PurifyOverlay(
                  placement: group[slot],
                  scale: scale,
                  serial: state.purifySerial,
                ),
              ),
            ),
      ],
    );
  }
}

/// Purification light pieces over one monster, timed from the purify start.
class _PurifyOverlay extends StatefulWidget {
  const _PurifyOverlay({
    required this.placement,
    required this.scale,
    required this.serial,
  });

  final MonsterPlacement placement;
  final int scale;
  final int serial;

  @override
  State<_PurifyOverlay> createState() => _PurifyOverlayState();
}

class _PurifyOverlayState extends State<_PurifyOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _purify;

  @override
  void initState() {
    super.initState();
    _purify = AnimationController(
      vsync: this,
      duration: AppDurations.monsterPurify,
    )..forward();
  }

  @override
  void dispose() {
    _purify.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.placement.def;
    return AnimatedBuilder(
      animation: _purify,
      builder: (context, _) => PurifyParticles(
        progress: _purify.value,
        scale: widget.scale,
        origin: widget.placement.origin,
        width: def.frameW,
        height: def.frameH,
      ),
    );
  }
}
