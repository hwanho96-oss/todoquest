import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/shop_category.dart';
import '../models/shop_item.dart';
import 'shop_catalog.dart';
import 'storage_keys.dart';

/// Owned / equipped shop items, persisted under [StorageKeys.shopOwned] /
/// [StorageKeys.shopEquipped].
mixin ShopStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  /// Current light-power balance ([AppState.gold]).
  int get gold;

  /// Spends light power; implemented by [AppState.spendGold].
  @protected
  Future<void> spendGold(int amount);

  final Set<String> _ownedIds = <String>{};
  final Map<ShopCategory, String> _equippedIds = <ShopCategory, String>{};

  /// Whether the player owns catalog item [id].
  bool isOwned(String id) => _ownedIds.contains(id);

  /// Equipped item id for [category], or null when nothing is equipped.
  String? equippedId(ShopCategory category) => _equippedIds[category];

  /// Unmodifiable owned id set (catalog ids only).
  Set<String> get ownedIds => Set.unmodifiable(_ownedIds);

  /// Buys [id] for its catalog price. Does not auto-equip.
  Future<ShopBuyResult> buyItem(String id) async {
    final item = ShopCatalog.byId(id);
    if (item == null) return ShopBuyResult.notEnoughLight;
    if (_ownedIds.contains(id)) return ShopBuyResult.alreadyOwned;
    if (gold < item.price) return ShopBuyResult.notEnoughLight;

    _ownedIds.add(id);
    await spendGold(item.price);
    notifyListeners();
    await _saveShop();
    return ShopBuyResult.success;
  }

  /// Equips owned [id] in its category (one slot per category).
  Future<void> equipItem(String id) async {
    if (!_ownedIds.contains(id)) return;
    final item = ShopCatalog.byId(id);
    if (item == null) return;
    if (_equippedIds[item.category] == id) return;

    _equippedIds[item.category] = id;
    notifyListeners();
    await _saveShop();
  }

  /// Clears the equipped slot for [category].
  Future<void> unequip(ShopCategory category) async {
    if (!_equippedIds.containsKey(category)) return;
    _equippedIds.remove(category);
    notifyListeners();
    await _saveShop();
  }

  /// Loads owned / equipped lists from [prefs].
  ///
  /// Unknown ids, retired `bg_*` ids, and unknown keys such as `background`
  /// are ignored.
  void loadShop(SharedPreferences prefs) {
    _ownedIds
      ..clear()
      ..addAll(_decodeOwned(readString(prefs, StorageKeys.shopOwned)));

    _equippedIds
      ..clear()
      ..addAll(_decodeEquipped(readString(prefs, StorageKeys.shopEquipped)));
  }

  Future<void> _saveShop() async {
    final prefs = storagePrefs;
    if (prefs == null) return;
    await prefs.setString(
      StorageKeys.shopOwned,
      jsonEncode(_ownedIds.toList(growable: false)),
    );
    await prefs.setString(
      StorageKeys.shopEquipped,
      jsonEncode({
        for (final entry in _equippedIds.entries) entry.key.name: entry.value,
      }),
    );
  }

  Set<String> _decodeOwned(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return {
        for (final e in list)
          if (e is String && ShopCatalog.contains(e)) e,
      };
    } catch (e) {
      debugPrint('Ignoring broken ${StorageKeys.shopOwned}: $e');
      return {};
    }
  }

  Map<ShopCategory, String> _decodeEquipped(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final result = <ShopCategory, String>{};
      for (final entry in map.entries) {
        final category = _categoryFromName(entry.key);
        final id = entry.value;
        if (category == null || id is! String) continue;
        if (!ShopCatalog.contains(id)) continue;
        if (!_ownedIds.contains(id)) continue;
        final item = ShopCatalog.byId(id);
        if (item == null || item.category != category) continue;
        result[category] = id;
      }
      return result;
    } catch (e) {
      debugPrint('Ignoring broken ${StorageKeys.shopEquipped}: $e');
      return {};
    }
  }

  ShopCategory? _categoryFromName(String name) {
    for (final category in ShopCategory.values) {
      if (category.name == name) return category;
    }
    return null;
  }
}
