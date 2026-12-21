import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_rules.dart';
import '../theme/app_durations.dart';
import 'storage_keys.dart';

/// Beach battle progress: wave, HP, and how often the boss was purified.
///
/// Each first completion of a task reserves [AppRules.battleDamagePerTask]. The reserved
/// damage lands when the hero attack reaches its impact. If another completion
/// restarts the attack first, the earlier reservation is applied right away.
mixin BattleStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  /// Bumped only when a completion happens before [TaskItem.goldAwarded] is set.
  int get battleAttackTick;

  int _wave = 0;
  int _hp = AppRules.beachWaveHp.first;
  int _bossClears = 0;
  int _seenTick = 0;
  int _pendingDamage = 0;
  int _deferredDamage = 0;
  int _hitSerial = 0;
  int _purifySerial = 0;
  int _bossNoticeSerial = 0;
  bool _purifying = false;
  bool _tickBound = false;
  int _mountedHeroes = 0;
  Timer? _purifyTimer;
  Timer? _noticeTimer;
  bool _bossNoticeVisible = false;
  final Map<String, int> _islandEpisodes = {};

  /// Current episode index of [islandId], from 0 to 4. Defaults to 0.
  int islandEpisode(String islandId) => _islandEpisodes[islandId] ?? 0;

  /// Selects the episode group shown on [islandId]. Not saved.
  void setIslandEpisode(String islandId, int index) {
    final next = index.clamp(0, 4);
    if (islandEpisode(islandId) == next) return;
    _islandEpisodes[islandId] = next;
    super.notifyListeners();
  }

  /// Beach wave index, 0 skeleton, 1 monkey sidekick, 2 monkey boss.
  int get beachWave => _wave;

  /// Current monster HP.
  int get beachHp => _hp;

  /// Full HP of the current wave.
  int get beachMaxHp => AppRules.beachWaveHp[_wave];

  /// How many times the monkey boss was purified.
  int get bossClearCount => _bossClears;

  /// True while the defeated monster plays its purification.
  bool get isPurifying => _purifying;

  /// Increases whenever damage lands, so the hit effect can replay.
  int get battleHitSerial => _hitSerial;

  /// Increases whenever a purification starts.
  int get purifySerial => _purifySerial;

  /// Increases whenever the boss-cleared notice should appear.
  int get bossNoticeSerial => _bossNoticeSerial;

  bool get bossNoticeVisible => _bossNoticeVisible;

  /// Damage reserved for the next impact and not applied yet.
  int get pendingBattleDamage => _pendingDamage;

  void loadBattle(SharedPreferences prefs) {
    _wave = 0;
    _hp = AppRules.beachWaveHp.first;
    _bossClears = 0;
    _seenTick = battleAttackTick;
    _tickBound = true;
    final raw = readString(prefs, StorageKeys.battleState);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final wave = json['wave'];
      final hp = json['hp'];
      final clears = json['bossClears'];
      if (wave is! int || hp is! int || clears is! int) return;
      if (wave < 0 || wave >= AppRules.beachWaveHp.length) return;
      if (hp < 0 || hp > AppRules.beachWaveHp[wave] || clears < 0) return;
      _wave = wave;
      _hp = hp;
      _bossClears = clears;
      if (_hp == 0) _advanceWave();
    } catch (error) {
      debugPrint('Ignoring broken battle_state_v1: $error');
      _wave = 0;
      _hp = AppRules.beachWaveHp.first;
      _bossClears = 0;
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
      if (_pendingDamage > 0) _applyPending();
      _pendingDamage += AppRules.battleDamagePerTask;
    }
  }

  /// Applies reserved damage at the hero attack impact.
  void applyBattleImpact() {
    if (_pendingDamage <= 0) return;
    _applyPending();
    super.notifyListeners();
  }

  /// A home hero appeared; impacts from any island drive the battle.
  void registerBattleHero() => _mountedHeroes++;

  /// If the last hero leaves before its impact, the reservation still lands.
  void unregisterBattleHero() {
    if (_mountedHeroes > 0) _mountedHeroes--;
    if (_mountedHeroes == 0 && _pendingDamage > 0) {
      _applyPending();
    }
  }

  void _applyPending() {
    final damage = _pendingDamage;
    _pendingDamage = 0;
    if (damage <= 0) return;
    _hitSerial++;
    if (_purifying) {
      _deferredDamage += damage;
    } else {
      _damage(damage);
    }
    _save();
  }

  void _damage(int damage) {
    _hp = (_hp - damage).clamp(0, beachMaxHp);
    if (_hp == 0) _startPurify();
  }

  void _startPurify() {
    _purifying = true;
    _purifySerial++;
    if (_wave == AppRules.beachWaveHp.length - 1) _bossClears++;
    _purifyTimer?.cancel();
    _purifyTimer = Timer(AppDurations.monsterPurify, _finishPurify);
  }

  void _finishPurify() {
    final wasBoss = _wave == AppRules.beachWaveHp.length - 1;
    _purifying = false;
    _advanceWave();
    if (wasBoss) {
      _bossNoticeSerial++;
      _bossNoticeVisible = true;
      _noticeTimer?.cancel();
      _noticeTimer = Timer(AppDurations.bossClearedNotice, () {
        _bossNoticeVisible = false;
        super.notifyListeners();
      });
    }
    final deferred = _deferredDamage;
    _deferredDamage = 0;
    if (deferred > 0) {
      _hitSerial++;
      _damage(deferred);
    }
    _save();
    super.notifyListeners();
  }

  void _advanceWave() {
    _wave = (_wave + 1) % AppRules.beachWaveHp.length;
    _hp = AppRules.beachWaveHp[_wave];
  }

  void _save() {
    final prefs = storagePrefs;
    if (prefs == null) return;
    unawaited(
      prefs.setString(
        StorageKeys.battleState,
        jsonEncode({'wave': _wave, 'hp': _hp, 'bossClears': _bossClears}),
      ),
    );
  }

  @override
  void dispose() {
    _purifyTimer?.cancel();
    _noticeTimer?.cancel();
    super.dispose();
  }
}
