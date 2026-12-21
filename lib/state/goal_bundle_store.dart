import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../core/app_rules.dart';
import '../models/goal_bundle.dart';
import 'storage_keys.dart';

/// Goal bundles, persisted under [StorageKeys.bundles].
mixin GoalBundleStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  AnalyticsService get analytics;

  /// True when premium lifts the free-plan bundle count limit.
  bool get isPremium;

  final List<GoalBundle> _bundles = [];

  List<GoalBundle> get bundles => List.unmodifiable(_bundles);

  /// Free plan cannot add once there are [AppRules.freeBundleLimit] bundles.
  bool get hasReachedFreeBundleLimit =>
      !isPremium && _bundles.length >= AppRules.freeBundleLimit;

  void addBundle(GoalBundle bundle) {
    if (hasReachedFreeBundleLimit) return;
    _bundles.add(bundle);
    analytics.logEvent(AnalyticsEvents.bundleCreated, {
      AnalyticsParams.goalKind: bundle.kind.name,
      AnalyticsParams.itemCount: bundle.items.length,
    });
    unawaited(_saveBundles());
    notifyListeners();
  }

  /// Removes the bundle with [bundleId] and persists the list.
  ///
  /// Unknown ids do nothing. Records of its items are removed separately.
  Future<void> deleteBundle(String bundleId) async {
    final index = _bundles.indexWhere((bundle) => bundle.id == bundleId);
    if (index < 0) return;
    _bundles.removeAt(index);
    await _saveBundles();
    notifyListeners();
  }

  @protected
  void loadBundles(SharedPreferences prefs) {
    final raw = readString(prefs, StorageKeys.bundles);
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
