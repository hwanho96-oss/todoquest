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

  /// Item id changes made while loading: new id → original shared id.
  final Map<String, String> _renamedItemIds = {};

  /// Copies of shared records for item ids renamed during [loadBundles].
  Map<String, String> get renamedItemIds => Map.unmodifiable(_renamedItemIds);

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
    _renamedItemIds.clear();
    if (_splitDuplicateItemIds()) {
      unawaited(
        prefs.setString(
          StorageKeys.bundles,
          jsonEncode([for (final b in _bundles) b.toJson()]),
        ),
      );
    }
  }

  /// Later bundles that reuse an earlier bundle's item id get
  /// `${bundle.id}_${existingId}`. Returns true when any id changed.
  bool _splitDuplicateItemIds() {
    final owners = <String, String>{};
    final used = <String>{
      for (final bundle in _bundles)
        for (final item in bundle.items) item.id,
    };
    var changed = false;
    for (var b = 0; b < _bundles.length; b++) {
      final bundle = _bundles[b];
      final items = <GoalItem>[];
      var bundleChanged = false;
      for (final item in bundle.items) {
        final owner = owners[item.id];
        if (owner == null || owner == bundle.id) {
          owners[item.id] = bundle.id;
          items.add(item);
          continue;
        }
        var nextId = '${bundle.id}_${item.id}';
        var suffix = 2;
        while (used.contains(nextId)) {
          nextId = '${bundle.id}_${item.id}_$suffix';
          suffix++;
        }
        used.add(nextId);
        owners[nextId] = bundle.id;
        _renamedItemIds[nextId] = item.id;
        items.add(
          GoalItem(
            id: nextId,
            name: item.name,
            period: item.period,
            target: item.target,
            unit: item.unit,
            step: item.step,
          ),
        );
        bundleChanged = true;
      }
      if (!bundleChanged) continue;
      changed = true;
      _bundles[b] = GoalBundle(
        id: bundle.id,
        name: bundle.name,
        kind: bundle.kind,
        tagId: bundle.tagId,
        items: List.unmodifiable(items),
        createdAt: bundle.createdAt,
      );
    }
    return changed;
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
