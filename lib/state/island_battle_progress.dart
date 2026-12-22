import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/app_rules.dart';
import '../theme/art_assets.dart';

/// Episode, HP, and boss clears of one island, plus transient hit effects.
class IslandBattleProgress {
  IslandBattleProgress(this.islandId)
    : hp = AppRules.islandEpisodeHp[islandId]!.first;

  final String islandId;
  int episode = 0;
  int hp;
  int bossClears = 0;
  int hitSerial = 0;
  int purifySerial = 0;
  int deferredDamage = 0;
  bool purifying = false;
  Timer? purifyTimer;

  List<int> get hpTable => AppRules.islandEpisodeHp[islandId]!;

  int get maxHp => hpTable[episode];

  bool get isBoss => episode == hpTable.length - 1;

  void reset() {
    episode = 0;
    hp = hpTable.first;
    bossClears = 0;
  }

  void fillHp() => hp = maxHp;

  Map<String, int> toJson() => {
    'episode': episode,
    'hp': hp,
    'bossClears': bossClears,
  };

  /// Restores one island. Invalid values leave that island at its defaults.
  void restore(Object? raw) {
    reset();
    if (raw is! Map) return;
    final episode = raw['episode'];
    final hp = raw['hp'];
    final clears = raw['bossClears'];
    if (episode is! int || hp is! int || clears is! int) return;
    if (episode < 0 || episode >= hpTable.length) return;
    if (hp < 0 || hp > hpTable[episode] || clears < 0) return;
    this.episode = episode;
    this.hp = hp;
    bossClears = clears;
  }
}

/// One reserved hit and the island selected when the task was completed.
class PendingIslandHit {
  const PendingIslandHit(this.islandId, this.damage);

  final String islandId;
  final int damage;
}

/// Reads `battle_state_v1`, including the old beach-only `{wave, hp, bossClears}`.
void restoreIslandBattles(
  String? raw,
  Map<String, IslandBattleProgress> islands,
) {
  for (final progress in islands.values) {
    progress.reset();
  }
  if (raw == null) return;
  try {
    final json = jsonDecode(raw);
    if (json is! Map) return;
    if (json.containsKey('wave') ||
        (json.containsKey('hp') && !json.containsKey('beach'))) {
      _restoreLegacyBeach(json, islands['beach']!);
      return;
    }
    for (final id in ArtAssets.islandIds) {
      islands[id]!.restore(json[id]);
    }
  } catch (error) {
    debugPrint('Ignoring broken battle_state_v1: $error');
    for (final progress in islands.values) {
      progress.reset();
    }
  }
}

/// Old beach waves were skeleton, sidekick, and boss. The boss maps to Ep 5.
void _restoreLegacyBeach(Map json, IslandBattleProgress beach) {
  final wave = json['wave'];
  final hp = json['hp'];
  final clears = json['bossClears'];
  if (wave is! int || hp is! int || clears is! int) return;
  if (wave < 0 || wave > 2 || hp < 0 || clears < 0) return;
  final episode = wave == 2 ? 4 : wave;
  final maxHp = beach.hpTable[episode];
  beach.episode = episode;
  beach.hp = hp.clamp(0, maxHp);
  beach.bossClears = clears;
}

String encodeIslandBattles(Map<String, IslandBattleProgress> islands) {
  return jsonEncode({
    for (final entry in islands.entries) entry.key: entry.value.toJson(),
  });
}
