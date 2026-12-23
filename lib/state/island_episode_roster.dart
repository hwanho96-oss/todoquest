import 'dart:math';

import 'package:flutter/painting.dart';

import '../models/monster_def.dart';
import '../theme/art_assets.dart';

/// One monster placed by its foot point on the 200×200 island.
class MonsterPlacement {
  const MonsterPlacement(this.def, this.foot, {this.representative = false});

  final MonsterDef def;
  final Offset foot;

  /// The leader of episodes 1–4, the middle sidekick of episode 5, or the
  /// episode 6 boss, carries the HP bar.
  final bool representative;

  /// Top-left of the sprite in source pixels, rounded.
  Offset get origin => Offset(
    (foot.dx - def.centerX).roundToDouble(),
    (foot.dy - def.feetRow).roundToDouble(),
  );
}

/// Monster groups for the four islands and their six episodes.
abstract final class IslandEpisodeRoster {
  static const int episodeCount = 6;

  /// Last minion-wave index. Episode 5 is sidekicks; episode 6 is the boss.
  static const int lastMinionEpisode = 3;

  /// Sidekick-only episode index.
  static const int sidekickEpisode = 4;

  /// Minion feet shared by episodes 1–4 on every island.
  static const List<Offset> minionFeet = [
    Offset(110, 140),
    Offset(115, 154),
    Offset(138, 153),
    Offset(156, 142),
  ];

  /// Leader foot shared by episodes 1–4 on every island. Never jittered.
  static const Offset leaderFoot = Offset(129, 137);

  /// Solo boss foot shared by episode 6 on every island.
  static const Offset bossFoot = Offset(134, 140);

  /// Inclusive x range that keeps jittered minions on the island.
  static const double minionSafeMinX = 100;
  static const double minionSafeMaxX = 168;

  /// Max left/right pixel shift applied to a minion's base x.
  static const int minionJitterPx = 5;

  /// Feet closer than this in y must keep a horizontal gap.
  static const double closeFootY = 12;

  /// Min x gap between two minions whose feet y differ by less than [closeFootY].
  static const double minionMinGapX = 16;

  /// Min x gap between a minion and the leader when their feet y are close.
  static const double leaderMinGapX = 20;

  static final Map<String, List<(MonsterDef, MonsterDef)>> _minionWaves = {
    'beach': [
      (MonsterDefs.island1Bat, MonsterDefs.i1Bat),
      (MonsterDefs.island1Goblin, MonsterDefs.i1Goblin),
      (MonsterDefs.island1Skeleton, MonsterDefs.i1Skeleton),
      (MonsterDefs.island1Spider, MonsterDefs.i1Spider),
    ],
    'green': [
      (MonsterDefs.island2Spirit, MonsterDefs.i2Spirit),
      (MonsterDefs.island2Sprout, MonsterDefs.i2Sprout),
      (MonsterDefs.island2Golem, MonsterDefs.i2Golem),
      (MonsterDefs.island2Flower, MonsterDefs.i2Flower),
    ],
    'volcano': [
      (MonsterDefs.island3Tribal, MonsterDefs.i3Ogre),
      (MonsterDefs.island3Ghost, MonsterDefs.i3Firecat),
      (MonsterDefs.island3Pumpkin, MonsterDefs.i3Pumpkin),
      (MonsterDefs.island3Purple, MonsterDefs.i3Crystal),
    ],
    'snow': [
      (MonsterDefs.island4Iceimp, MonsterDefs.i4Iceimp),
      (MonsterDefs.island4Crystal, MonsterDefs.i4Wisp),
      (MonsterDefs.island4IceimpBig, MonsterDefs.i4Icebear),
      (MonsterDefs.island4Snowbeast, MonsterDefs.i4Snowbeast),
    ],
  };

  static final Map<String, (MonsterDef, List<Offset>)> _sidekicks = {
    'beach': (
      MonsterDefs.monkeySidekick,
      [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
    ),
    'green': (
      MonsterDefs.toad,
      [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
    ),
    'volcano': (
      MonsterDefs.eyeball,
      [Offset(128, 148), Offset(150, 153), Offset(170, 146)],
    ),
    'snow': (
      MonsterDefs.iceKnight,
      [Offset(124, 148), Offset(146, 153), Offset(166, 147)],
    ),
  };

  static final Map<String, MonsterDef> _bosses = {
    'beach': MonsterDefs.monkey,
    'green': MonsterDefs.croc,
    'volcano': MonsterDefs.snake,
    'snow': MonsterDefs.iceking,
  };

  /// Monsters of [episode] (0–5) on [islandId], in slot order.
  ///
  /// [bossClears] seeds minion x-jitter so a wave keeps its feet across rebuilds.
  static List<MonsterPlacement> group(
    String islandId,
    int episode, {
    int bossClears = 0,
  }) {
    final id = ArtAssets.normalizeIslandId(islandId);
    final ep = episode.clamp(0, episodeCount - 1);
    if (ep <= lastMinionEpisode) {
      final wave = _minionWaves[id]![ep];
      return _minionGroup(wave.$1, wave.$2, _waveRandom(id, ep, bossClears));
    }
    if (ep == sidekickEpisode) {
      final pack = _sidekicks[id]!;
      return [
        for (var i = 0; i < pack.$2.length; i++)
          MonsterPlacement(pack.$1, pack.$2[i], representative: i == 1),
      ];
    }
    return [MonsterPlacement(_bosses[id]!, bossFoot, representative: true)];
  }

  static Random _waveRandom(String islandId, int episode, int bossClears) {
    return Random(Object.hash(islandId, episode, bossClears));
  }

  static List<MonsterPlacement> _minionGroup(
    MonsterDef minion,
    MonsterDef leader,
    Random rng,
  ) {
    final placed = <Offset>[];
    for (final base in minionFeet) {
      placed.add(_placeMinion(base, rng, placed));
    }
    return [
      for (final foot in placed) MonsterPlacement(minion, foot),
      MonsterPlacement(leader, leaderFoot, representative: true),
    ];
  }

  static Offset _placeMinion(Offset base, Random rng, List<Offset> placed) {
    final rolledX = _clampMinionX(
      base.dx + rng.nextInt(minionJitterPx * 2 + 1) - minionJitterPx,
    );
    final rolled = Offset(rolledX, base.dy);
    if (_minionFits(rolled, placed)) return rolled;

    final minX = _clampMinionX(base.dx - minionJitterPx);
    final maxX = _clampMinionX(base.dx + minionJitterPx);
    for (var x = minX; x <= maxX; x++) {
      if (x == rolledX) continue;
      final candidate = Offset(x, base.dy);
      if (_minionFits(candidate, placed)) return candidate;
    }
    return Offset(base.dx, base.dy);
  }

  static double _clampMinionX(num x) =>
      x.clamp(minionSafeMinX, minionSafeMaxX).toDouble();

  static bool _minionFits(Offset foot, List<Offset> placed) {
    if (_tooClose(foot, leaderFoot, leaderMinGapX)) return false;
    for (final other in placed) {
      if (_tooClose(foot, other, minionMinGapX)) return false;
    }
    return true;
  }

  static bool _tooClose(Offset a, Offset b, double minGapX) {
    if ((a.dy - b.dy).abs() >= closeFootY) return false;
    return (a.dx - b.dx).abs() < minGapX;
  }
}
