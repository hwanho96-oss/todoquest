import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_rules.dart';
import '../theme/app_durations.dart';
import '../theme/art_assets.dart';
import 'island_battle_progress.dart';
import 'storage_keys.dart';

/// Island battle progress: episode, HP, and boss clears for each island.
///
/// Each first completion of a task reserves [heroAttackPower] against the island
/// selected at that moment. The reserved damage lands when the hero attack
/// reaches its impact. If another completion restarts the attack first, the
/// earlier reservation is applied right away.
mixin BattleStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  /// Island currently selected on the home scene.
  String get islandId;

  /// Grants bonus XP when an episode boss is defeated.
  Future<bool> gainXp(int amount);

  /// Bumped only when a completion happens before [TaskItem.goldAwarded] is set.
  int get battleAttackTick;

  final Map<String, IslandBattleProgress> _islands = {
    for (final id in ArtAssets.islandIds) id: IslandBattleProgress(id),
  };
  final List<PendingIslandHit> _pendingHits = [];
  int _seenTick = 0;
  int _bossNoticeSerial = 0;
  int _mountedHeroes = 0;
  Timer? _noticeTimer;
  bool _bossNoticeVisible = false;
  String? _bossNoticeIslandId;
  String? _pendingStoryFromIslandId;
  bool _tickBound = false;

  IslandBattleProgress _island(String id) =>
      _islands[ArtAssets.normalizeIslandId(id)]!;

  String get _selectedIsland => ArtAssets.normalizeIslandId(islandId);

  /// Attack of the equipped weapon, or [AppRules.battleDamagePerTask] if none.
  int get equippedWeaponAttack;

  /// Extra boss damage percent of the equipped weapon.
  int get equippedWeaponBossBonusPercent;

  /// Damage dealt by one first completion. Weapon and pet bonuses join here.
  ///
  /// On the boss episode of the selected island, the equipped weapon's boss
  /// bonus damage percent is applied.
  int get heroAttackPower {
    final attack = equippedWeaponAttack;
    if (equippedWeaponBossBonusPercent <= 0 ||
        !_island(_selectedIsland).isBoss) {
      return attack;
    }
    return (attack * (100 + equippedWeaponBossBonusPercent) / 100).round();
  }

  /// Current episode index of [islandId], from 0 to 4. Defaults to 0.
  int islandEpisode(String islandId) => _island(islandId).episode;

  /// Selects the episode group shown on [islandId] and fills that episode's HP.
  void setIslandEpisode(String islandId, int index) {
    final progress = _island(islandId);
    final next = index.clamp(0, progress.hpTable.length - 1);
    if (progress.episode == next) return;
    progress.episode = next;
    progress.fillHp();
    _save();
    super.notifyListeners();
  }

  int islandHp(String islandId) => _island(islandId).hp;

  int islandMaxHp(String islandId) => _island(islandId).maxHp;

  int islandBossClears(String islandId) => _island(islandId).bossClears;

  bool isIslandPurifying(String islandId) => _island(islandId).purifying;

  int islandHitSerial(String islandId) => _island(islandId).hitSerial;

  int islandPurifySerial(String islandId) => _island(islandId).purifySerial;

  /// Episode index of the selected island.
  int get beachWave => islandEpisode(_selectedIsland);

  /// Current HP of the selected island.
  int get beachHp => islandHp(_selectedIsland);

  /// Full HP of the selected island's current episode.
  int get beachMaxHp => islandMaxHp(_selectedIsland);

  /// Boss clears of the selected island.
  int get bossClearCount => islandBossClears(_selectedIsland);

  /// True while the selected island's defeated monsters play purification.
  bool get isPurifying => isIslandPurifying(_selectedIsland);

  int get battleHitSerial => islandHitSerial(_selectedIsland);

  int get purifySerial => islandPurifySerial(_selectedIsland);

  int get bossNoticeSerial => _bossNoticeSerial;

  bool get bossNoticeVisible => _bossNoticeVisible;

  /// Island whose boss-cleared notice is showing, if any.
  String? get bossNoticeIslandId => _bossNoticeIslandId;

  bool isBossNoticeVisibleOn(String islandId) =>
      _bossNoticeVisible &&
      _bossNoticeIslandId == ArtAssets.normalizeIslandId(islandId);

  /// Island whose boss was purified and whose story has not been shown yet.
  String? get pendingStoryFromIslandId => _pendingStoryFromIslandId;

  /// Returns the pending story island once, then clears the hook.
  String? consumePendingStory() {
    final id = _pendingStoryFromIslandId;
    _pendingStoryFromIslandId = null;
    return id;
  }

  /// Damage reserved for the next impact and not applied yet.
  int get pendingBattleDamage =>
      _pendingHits.fold(0, (sum, hit) => sum + hit.damage);

  /// Returns every island battle to its first-launch progress.
  void resetBattleToInitial() {
    for (final progress in _islands.values) {
      progress.purifyTimer?.cancel();
      progress.purifyTimer = null;
      progress.purifying = false;
      progress.deferredDamage = 0;
      progress.hitSerial = 0;
      progress.purifySerial = 0;
      progress.reset();
    }
    _pendingHits.clear();
    _noticeTimer?.cancel();
    _bossNoticeVisible = false;
    _bossNoticeIslandId = null;
    _pendingStoryFromIslandId = null;
    _seenTick = battleAttackTick;
  }

  void loadBattle(SharedPreferences prefs) {
    _seenTick = battleAttackTick;
    _tickBound = true;
    restoreIslandBattles(readString(prefs, StorageKeys.battleState), _islands);
    for (final progress in _islands.values) {
      if (progress.hp == 0) _advanceEpisode(progress);
    }
  }

  @override
  void notifyListeners() {
    if (_tickBound) _observeCompletions();
    super.notifyListeners();
  }

  void _observeCompletions() {
    final tick = battleAttackTick;
    if (tick <= _seenTick) {
      _seenTick = tick;
      return;
    }
    final added = tick - _seenTick;
    _seenTick = tick;
    for (var i = 0; i < added; i++) {
      if (_pendingHits.isNotEmpty) _applyPending();
      _pendingHits.add(PendingIslandHit(_selectedIsland, heroAttackPower));
    }
  }

  /// Applies reserved damage at the hero attack impact.
  void applyBattleImpact() {
    if (_pendingHits.isEmpty) return;
    _applyPending();
    super.notifyListeners();
  }

  /// A home hero appeared; impacts from any island drive the battle.
  void registerBattleHero() => _mountedHeroes++;

  /// If the last hero leaves before its impact, the reservation still lands.
  void unregisterBattleHero() {
    if (_mountedHeroes > 0) _mountedHeroes--;
    if (_mountedHeroes == 0 && _pendingHits.isNotEmpty) {
      _applyPending();
    }
  }

  void _applyPending() {
    final hits = List<PendingIslandHit>.of(_pendingHits);
    _pendingHits.clear();
    for (final hit in hits) {
      if (hit.damage <= 0) continue;
      final progress = _island(hit.islandId);
      progress.hitSerial++;
      if (progress.purifying) {
        progress.deferredDamage += hit.damage;
      } else {
        _damage(progress, hit.damage);
      }
    }
    _save();
  }

  void _damage(IslandBattleProgress progress, int damage) {
    progress.hp = (progress.hp - damage).clamp(0, progress.maxHp);
    if (progress.hp == 0) _startPurify(progress);
  }

  void _startPurify(IslandBattleProgress progress) {
    progress.purifying = true;
    progress.purifySerial++;
    if (progress.isBoss) {
      progress.bossClears++;
      unawaited(gainXp(AppRules.xpPerBossClear));
    }
    progress.purifyTimer?.cancel();
    progress.purifyTimer = Timer(
      AppDurations.monsterPurify,
      () => _finishPurify(progress),
    );
  }

  void _finishPurify(IslandBattleProgress progress) {
    final wasBoss = progress.isBoss;
    progress.purifying = false;
    _advanceEpisode(progress);
    if (wasBoss) {
      _pendingStoryFromIslandId = progress.islandId;
      _bossNoticeSerial++;
      _bossNoticeVisible = true;
      _bossNoticeIslandId = progress.islandId;
      _noticeTimer?.cancel();
      _noticeTimer = Timer(AppDurations.bossClearedNotice, () {
        _bossNoticeVisible = false;
        super.notifyListeners();
      });
    }
    final deferred = progress.deferredDamage;
    progress.deferredDamage = 0;
    if (deferred > 0) {
      progress.hitSerial++;
      _damage(progress, deferred);
    }
    _save();
    super.notifyListeners();
  }

  void _advanceEpisode(IslandBattleProgress progress) {
    progress.episode = progress.isBoss ? 0 : progress.episode + 1;
    progress.fillHp();
  }

  void _save() {
    final prefs = storagePrefs;
    if (prefs == null) return;
    unawaited(
      prefs.setString(StorageKeys.battleState, encodeIslandBattles(_islands)),
    );
  }

  @override
  void dispose() {
    for (final progress in _islands.values) {
      progress.purifyTimer?.cancel();
    }
    _noticeTimer?.cancel();
    super.dispose();
  }
}
