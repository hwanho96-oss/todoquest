import 'package:flutter/painting.dart';

import '../models/monster_def.dart';
import '../theme/art_assets.dart';

/// One monster placed by its foot point on the 200×200 island.
class MonsterPlacement {
  const MonsterPlacement(this.def, this.foot, {this.representative = false});

  final MonsterDef def;
  final Offset foot;

  /// The leader of episodes 1–4, or the boss of episode 5, carries the HP bar.
  final bool representative;

  /// Top-left of the sprite in source pixels, rounded.
  Offset get origin => Offset(
    (foot.dx - def.centerX).roundToDouble(),
    (foot.dy - def.feetRow).roundToDouble(),
  );
}

/// Monster groups for the four islands and their five episodes.
abstract final class IslandEpisodeRoster {
  static const int episodeCount = 5;

  /// Minion feet shared by episodes 1–4 on every island.
  static const List<Offset> minionFeet = [
    Offset(134, 135),
    Offset(144, 151),
    Offset(160, 152),
    Offset(182, 136),
  ];

  /// Leader foot shared by episodes 1–4 on every island.
  static const Offset leaderFoot = Offset(165, 132);

  static List<MonsterPlacement> _group(MonsterDef minion, MonsterDef leader) {
    return [
      for (final foot in minionFeet) MonsterPlacement(minion, foot),
      MonsterPlacement(leader, leaderFoot, representative: true),
    ];
  }

  static List<MonsterPlacement> _bossGroup(
    MonsterDef boss,
    Offset bossFoot,
    MonsterDef sidekick,
    List<Offset> sidekickFeet,
  ) {
    return [
      MonsterPlacement(boss, bossFoot, representative: true),
      for (final foot in sidekickFeet) MonsterPlacement(sidekick, foot),
    ];
  }

  static final Map<String, List<List<MonsterPlacement>>> _episodes = {
    'beach': [
      _group(MonsterDefs.island1Bat, MonsterDefs.i1Bat),
      _group(MonsterDefs.island1Goblin, MonsterDefs.i1Goblin),
      _group(MonsterDefs.island1Skeleton, MonsterDefs.i1Skeleton),
      _group(MonsterDefs.island1Spider, MonsterDefs.i1Spider),
      _bossGroup(
        MonsterDefs.monkey,
        const Offset(158, 130),
        MonsterDefs.monkeySidekick,
        const [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
      ),
    ],
    'green': [
      _group(MonsterDefs.island2Spirit, MonsterDefs.i2Spirit),
      _group(MonsterDefs.island2Sprout, MonsterDefs.i2Sprout),
      _group(MonsterDefs.island2Golem, MonsterDefs.i2Golem),
      _group(MonsterDefs.island2Flower, MonsterDefs.i2Flower),
      _bossGroup(
        MonsterDefs.croc,
        const Offset(158, 126),
        MonsterDefs.toad,
        const [Offset(112, 150), Offset(136, 155), Offset(158, 150)],
      ),
    ],
    'volcano': [
      _group(MonsterDefs.island3Tribal, MonsterDefs.i3Ogre),
      _group(MonsterDefs.island3Ghost, MonsterDefs.i3Firecat),
      _group(MonsterDefs.island3Pumpkin, MonsterDefs.i3Pumpkin),
      _group(MonsterDefs.island3Purple, MonsterDefs.i3Crystal),
      _bossGroup(
        MonsterDefs.snake,
        const Offset(160, 124),
        MonsterDefs.eyeball,
        const [Offset(128, 148), Offset(150, 153), Offset(170, 146)],
      ),
    ],
    'snow': [
      _group(MonsterDefs.island4Iceimp, MonsterDefs.i4Iceimp),
      _group(MonsterDefs.island4Crystal, MonsterDefs.i4Wisp),
      _group(MonsterDefs.island4IceimpBig, MonsterDefs.i4Icebear),
      _group(MonsterDefs.island4Snowbeast, MonsterDefs.i4Snowbeast),
      _bossGroup(
        MonsterDefs.iceking,
        const Offset(160, 124),
        MonsterDefs.iceKnight,
        const [Offset(124, 148), Offset(146, 153), Offset(166, 147)],
      ),
    ],
  };

  /// Monsters of [episode] (0–4) on [islandId], in slot order.
  static List<MonsterPlacement> group(String islandId, int episode) {
    final episodes = _episodes[ArtAssets.normalizeIslandId(islandId)]!;
    return episodes[episode.clamp(0, episodeCount - 1)];
  }
}
