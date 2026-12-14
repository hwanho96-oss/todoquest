import 'dart:convert';

import 'package:flutter/foundation.dart';

/// SharedPreferences keys for persisted user data.
abstract final class StorageKeys {
  static const String tasks = 'tasks_v1';
  static const String bundles = 'bundles_v1';
  static const String goalRecords = 'goal_records_v1';
  static const String lastRolloverDay = 'last_rollover_day_v1';
  static const String firstTaskCompleted = 'first_task_completed_v1';
  static const String shopOwned = 'shop_owned_v1';
  static const String shopEquipped = 'shop_equipped_v1';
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
