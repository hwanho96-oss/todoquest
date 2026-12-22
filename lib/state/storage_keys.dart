import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences keys for persisted user data.
abstract final class StorageKeys {
  static const String tasks = 'tasks_v1';
  static const String bundles = 'bundles_v1';
  static const String goalRecords = 'goal_records_v1';
  static const String lastRolloverDay = 'last_rollover_day_v1';
  static const String firstTaskCompleted = 'first_task_completed_v1';
  static const String shopOwned = 'shop_owned_v1';
  static const String shopEquipped = 'shop_equipped_v1';

  /// Per-weapon upgrade levels, keyed by weapon catalog id.
  static const String shopWeaponLevels = 'shop_weapon_levels_v1';

  /// Beach battle: wave index, current HP, boss purification count.
  static const String battleState = 'battle_state_v1';

  /// Light power earned on [goldEarnedDay] (daily cap bookkeeping).
  static const String goldEarnedToday = 'gold_earned_today_v1';

  /// `dateKey` of the day [goldEarnedToday] belongs to.
  static const String goldEarnedDay = 'gold_earned_day_v1';

  /// Whether the premium plan is unlocked (no payment integration yet).
  static const String isPremium = 'is_premium_v1';

  /// My Home furniture placement and room background theme.
  static const String myHomeState = 'my_home_state_v1';

  /// Selected app language code; missing means follow the system language.
  static const String localeCode = 'locale_code_v1';

  /// Whether the daily reminder is enabled.
  static const String reminderEnabled = 'reminder_enabled_v1';

  /// Hour of the daily reminder, 0–23.
  static const String reminderHour = 'reminder_hour_v1';

  /// Minute of the daily reminder, 0–59.
  static const String reminderMinute = 'reminder_minute_v1';

  /// Whether sound effects are enabled.
  static const String sfxEnabled = 'sfx_enabled_v1';

  /// Accumulated user experience points.
  static const String userXp = 'user_xp_v1';
}

/// Stored string for [key]; null when missing or stored as another type.
String? readString(SharedPreferences p, String key) {
  final value = p.get(key);
  return value is String ? value : null;
}

/// Stored int for [key]; null when missing or stored as another type.
int? readInt(SharedPreferences p, String key) {
  final value = p.get(key);
  return value is int ? value : null;
}

/// Stored bool for [key]; null when missing or stored as another type.
bool? readBool(SharedPreferences p, String key) {
  final value = p.get(key);
  return value is bool ? value : null;
}

/// Decodes a JSON list of objects; broken data yields an empty list.
List<T> decodeJsonList<T>(
  String raw,
  T Function(Map<String, dynamic> json) fromJson,
  String label,
) {
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    return [for (final e in list) fromJson(e as Map<String, dynamic>)];
  } catch (e) {
    debugPrint('Ignoring broken $label: $e');
    return [];
  }
}
