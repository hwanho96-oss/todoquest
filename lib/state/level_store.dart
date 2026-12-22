import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_rules.dart';
import 'storage_keys.dart';

/// Accumulated user XP and the level derived from it.
mixin LevelStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  int _totalXp = 0;

  /// Total XP earned so far.
  int get totalXp => _totalXp;

  /// Current user level, from 1 to [AppRules.maxUserLevel].
  int get userLevel => _levelState().level;

  /// XP collected inside the current level.
  int get xpIntoCurrentLevel => _levelState().into;

  /// XP needed to advance from the current level to the next.
  int get xpForNextLevel => AppRules.xpRequiredForLevelUp(userLevel);

  /// Progress toward the next level, from 0.0 to 1.0.
  double get levelProgress {
    if (userLevel >= AppRules.maxUserLevel) return 1;
    final need = xpForNextLevel;
    if (need <= 0) return 1;
    return (xpIntoCurrentLevel / need).clamp(0.0, 1.0);
  }

  ({int level, int into}) _levelState() {
    var level = 1;
    var remaining = _totalXp;
    while (level < AppRules.maxUserLevel) {
      final need = AppRules.xpRequiredForLevelUp(level);
      if (remaining < need) break;
      remaining -= need;
      level++;
    }
    return (level: level, into: remaining);
  }

  /// Adds [amount] XP, persists it, and returns true when the level rose.
  Future<bool> gainXp(int amount) async {
    if (amount <= 0) return false;
    final before = userLevel;
    _totalXp += amount;
    notifyListeners();
    final prefs = storagePrefs;
    if (prefs != null) {
      await prefs.setInt(StorageKeys.userXp, _totalXp);
    }
    return userLevel > before;
  }

  /// Restores accumulated XP from [prefs].
  void loadLevel(SharedPreferences prefs) {
    final stored = readInt(prefs, StorageKeys.userXp) ?? 0;
    _totalXp = stored < 0 ? 0 : stored;
  }

  /// Clears accumulated XP in memory.
  void resetLevelToInitial() {
    _totalXp = 0;
  }
}
