import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/goal_bundle.dart';
import 'storage_keys.dart';

/// Goal bundles, persisted under [StorageKeys.bundles].
mixin GoalBundleStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  final List<GoalBundle> _bundles = [];

  List<GoalBundle> get bundles => List.unmodifiable(_bundles);

  void addBundle(GoalBundle bundle) {
    _bundles.add(bundle);
    unawaited(_saveBundles());
    notifyListeners();
  }

  @protected
  void loadBundles(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.bundles);
    _bundles
      ..clear()
      ..addAll(
        raw == null
            ? const []
            : decodeJsonList(raw, GoalBundle.fromJson, StorageKeys.bundles),
      );
  }

  Future<void> _saveBundles() async {
    final prefs = storagePrefs;
    if (prefs == null) return;
    await prefs.setString(
      StorageKeys.bundles,
      jsonEncode([for (final b in _bundles) b.toJson()]),
    );
  }
}
