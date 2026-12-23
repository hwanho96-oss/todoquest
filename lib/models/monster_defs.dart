part of 'monster_def.dart';

/// Every monster sprite used by the island episode groups.
abstract final class MonsterDefs {
  static final island1Bat = _minion(
    'island1_bat',
    'assets/monsters/beach/island1_bat_idle_4f.png',
    14,
    7.5,
    flying: true,
  );
  static final island1Goblin = _minion(
    'island1_goblin',
    'assets/monsters/beach/island1_goblin_idle_2f.png',
    15,
    7.5,
  );
  static final island1Skeleton = _minion(
    'island1_skeleton',
    ArtAssets.beachSkeletonIdle,
    14,
    8,
  );
  static final island1Spider = _minion(
    'island1_spider',
    'assets/monsters/beach/island1_spider_idle_2f.png',
    14,
    7.5,
  );

  static final island2Spirit = _minion(
    'island2_spirit',
    'assets/monsters/green/island2_spirit_idle_4f.png',
    17,
    7,
    flying: true,
    frameH: 18,
  );
  static final island2Sprout = _minion(
    'island2_sprout',
    'assets/monsters/green/island2_sprout_idle_2f.png',
    13,
    7.5,
  );
  static final island2Golem = _minion(
    'island2_golem',
    'assets/monsters/green/island2_golem_idle_2f.png',
    15,
    7.5,
  );
  static final island2Flower = _minion(
    'island2_flower',
    'assets/monsters/green/island2_flower_idle_2f.png',
    15,
    7,
  );

  static final island3Tribal = _minion(
    'island3_tribal',
    'assets/monsters/volcano/island3_tribal_idle_2f.png',
    14,
    7.5,
  );
  static final island3Ghost = _minion(
    'island3_ghost',
    'assets/monsters/volcano/island3_ghost_idle_4f.png',
    17,
    7.5,
    flying: true,
    frameH: 18,
  );
  static final island3Pumpkin = _minion(
    'island3_pumpkin',
    'assets/monsters/volcano/island3_pumpkin_idle_2f.png',
    15,
    7.5,
  );
  static final island3Purple = _minion(
    'island3_purple',
    'assets/monsters/volcano/island3_purple_idle_2f.png',
    15,
    7.5,
  );

  static final island4Iceimp = _minion(
    'island4_iceimp',
    'assets/monsters/snow/island4_iceimp_idle_2f.png',
    15,
    7.5,
  );
  static final island4Crystal = _minion(
    'island4_crystal',
    'assets/monsters/snow/island4_crystal_idle_4f.png',
    16,
    7.5,
    flying: true,
    frameH: 18,
  );
  static final island4IceimpBig = _minion(
    'island4_iceimp_big',
    'assets/monsters/snow/island4_iceimp_big_idle_2f.png',
    15,
    7.5,
  );
  static final island4Snowbeast = _minion(
    'island4_snowbeast',
    'assets/monsters/snow/island4_snowbeast_idle_2f.png',
    14,
    7.5,
  );

  static final i1Bat = _leader(
    'i1_bat',
    'assets/monsters/beach/i1_bat_idle_8f.png',
    30,
    15.5,
    steps: true,
  );
  static final i1Goblin = _leader(
    'i1_goblin',
    'assets/monsters/beach/i1_goblin_idle_8f.png',
    30,
    15.5,
  );
  static final i1Skeleton = _leader(
    'i1_skeleton',
    'assets/monsters/beach/i1_skeleton_idle_8f.png',
    29,
    14.5,
  );
  static final i1Spider = _leader(
    'i1_spider',
    'assets/monsters/beach/i1_spider_idle_8f.png',
    30,
    15.5,
  );

  static final i2Spirit = _leader(
    'i2_spirit',
    'assets/monsters/green/i2_spirit_idle_8f.png',
    30,
    14.5,
  );
  static final i2Golem = _leader(
    'i2_golem',
    'assets/monsters/green/i2_golem_idle_8f.png',
    26,
    15.5,
  );
  static final i2Sprout = _leader(
    'i2_sprout',
    'assets/monsters/green/i2_sprout_idle_8f.png',
    25,
    15.5,
  );
  static final i2Flower = _leader(
    'i2_flower',
    'assets/monsters/green/i2_flower_idle_8f.png',
    26,
    15.5,
  );

  static final i3Ogre = _leader(
    'i3_ogre',
    'assets/monsters/volcano/i3_ogre_idle_8f.png',
    28,
    15.5,
  );
  static final i3Firecat = _leader(
    'i3_firecat',
    'assets/monsters/volcano/i3_firecat_idle_8f.png',
    27,
    15.5,
  );
  static final i3Pumpkin = _leader(
    'i3_pumpkin',
    'assets/monsters/volcano/i3_pumpkin_idle_8f.png',
    26,
    15.5,
  );
  static final i3Crystal = _leader(
    'i3_crystal',
    'assets/monsters/volcano/i3_crystal_idle_8f.png',
    29,
    15.5,
  );

  static final i4Iceimp = _leader(
    'i4_iceimp',
    'assets/monsters/snow/i4_iceimp_idle_8f.png',
    26,
    15.5,
  );
  static final i4Wisp = _leader(
    'i4_wisp',
    'assets/monsters/snow/i4_wisp_idle_8f.png',
    26,
    15,
    steps: true,
  );
  static final i4Icebear = _leader(
    'i4_icebear',
    'assets/monsters/snow/i4_icebear_idle_8f.png',
    29,
    17,
  );
  static final i4Snowbeast = _leader(
    'i4_snowbeast',
    'assets/monsters/snow/i4_snowbeast_idle_8f.png',
    28,
    15,
  );

  static final monkeySidekick = _leader(
    'monkey_sidekick',
    ArtAssets.beachMonkeySidekickIdle,
    24,
    13.5,
    shadowDx: -2,
  );
  static final toad = _leader(
    'toad',
    'assets/monsters/green/toad_idle_8f.png',
    29,
    15.5,
  );
  static final eyeball = _leader(
    'eyeball',
    'assets/monsters/volcano/eyeball_idle_8f.png',
    29,
    15.5,
    steps: true,
  );
  static final iceKnight = _leader(
    'ice_knight',
    'assets/monsters/snow/ice_knight_idle_8f.png',
    28,
    15,
  );

  static final monkey = _boss(
    'monkey',
    ArtAssets.beachMonkeyBossIdle,
    5,
    AppDurations.monkeyBossIdleFrame.inMilliseconds,
    73,
    44,
  );
  static final croc = _boss(
    'croc',
    'assets/monsters/green/croc_idle_10f.png',
    10,
    AppDurations.longBossIdleFrame.inMilliseconds,
    77,
    43.5,
  );
  static final snake = _boss(
    'snake',
    'assets/monsters/volcano/snake_idle_10f.png',
    10,
    AppDurations.longBossIdleFrame.inMilliseconds,
    80,
    44.5,
  );
  static final iceking = _boss(
    'iceking',
    'assets/monsters/snow/iceking_idle_10f.png',
    10,
    AppDurations.longBossIdleFrame.inMilliseconds,
    82.5,
    47.8,
  );
}
