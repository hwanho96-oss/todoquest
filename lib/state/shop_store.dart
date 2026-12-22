import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_rules.dart';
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

  /// Current user level, used to gate level-unlock weapons.
  int get userLevel;

  /// Spends light power; implemented by [AppState.spendGold].
  @protected
  Future<void> spendGold(int amount);

  final Set<String> _ownedIds = <String>{};
  final Map<ShopCategory, String> _equippedIds = <ShopCategory, String>{};
  final Map<String, int> _weaponLevels = <String, int>{};

  /// Highest level a weapon can reach.
  static const int maxWeaponLevel = 10;

  /// Upgrade level of each weapon that has been upgraded. Missing ids are 1.
  Map<String, int> get weaponLevels => Map.unmodifiable(_weaponLevels);

  /// Upgrade level of weapon [id], from 1 to [maxWeaponLevel].
  int weaponLevel(String id) =>
      (_weaponLevels[id] ?? 1).clamp(1, maxWeaponLevel);

  /// Base attack of weapon [id] at level 1.
  static int weaponBaseAttack(String id) => switch (id) {
    'weapon_bow' || 'weapon_staff' => 15,
    'weapon_knight_sword' || 'weapon_steel_sword' => 18,
    'weapon_magic_staff' => 22,
    'weapon_hunter_bow' => 26,
    _ => 12,
  };

  /// Light power needed to raise weapon [id] from level 1.
  static int weaponBaseUpgradeCost(String id) => switch (id) {
    'weapon_bow' || 'weapon_staff' => 80,
    'weapon_knight_sword' => 120,
    'weapon_steel_sword' => 90,
    'weapon_magic_staff' => 110,
    'weapon_hunter_bow' => 130,
    _ => 40,
  };

  /// Whether weapon [id] is shown with the rare badge.
  static bool weaponIsRare(String id) =>
      id == 'weapon_bow' || id == 'weapon_staff' || id == 'weapon_knight_sword';

  /// Attack of weapon [id] at [level]: base attack + (level - 1) * 8.
  static int weaponAttackAt(String id, int level) =>
      weaponBaseAttack(id) + (level - 1) * 8;

  /// Boss bonus damage percent of a weapon at [level]: level * 5.
  static int weaponBossBonusPercentAt(int level) => level * 5;

  /// Extra light power from a todo completion at [level]: level * 2.
  static int weaponTodoBonusAt(int level) => level * 2;

  /// Light power needed to raise weapon [id] from [level] to the next level.
  static int weaponUpgradeCost(String id, int level) =>
      weaponBaseUpgradeCost(id) * level;

  /// Attack of the currently equipped weapon, including its level.
  int get equippedWeaponAttack {
    final id = equippedId(ShopCategory.weapon);
    if (id == null) return AppRules.battleDamagePerTask;
    return weaponAttackAt(id, weaponLevel(id));
  }

  /// Boss bonus damage percent of the equipped weapon; 0 when none is equipped.
  int get equippedWeaponBossBonusPercent {
    final id = equippedId(ShopCategory.weapon);
    if (id == null) return 0;
    return weaponBossBonusPercentAt(weaponLevel(id));
  }

  /// Extra light power granted by the equipped weapon on a todo completion.
  int get taskCompletionLightBonus {
    final id = equippedId(ShopCategory.weapon);
    if (id == null) return 0;
    return weaponTodoBonusAt(weaponLevel(id));
  }

  /// Raises owned weapon [id] by one level and spends its upgrade cost.
  Future<WeaponUpgradeResult> upgradeWeapon(String id) async {
    final item = ShopCatalog.byId(id);
    if (item == null ||
        item.category != ShopCategory.weapon ||
        !_ownedIds.contains(id)) {
      return WeaponUpgradeResult.notOwned;
    }
    final level = weaponLevel(id);
    if (level >= maxWeaponLevel) return WeaponUpgradeResult.maxLevel;
    final cost = weaponUpgradeCost(id, level);
    if (gold < cost) return WeaponUpgradeResult.notEnoughLight;

    await spendGold(cost);
    _weaponLevels[id] = level + 1;
    notifyListeners();
    await _saveShop();
    return WeaponUpgradeResult.success;
  }

  /// Whether the player owns catalog item [id].
  bool isOwned(String id) => _ownedIds.contains(id);

  /// Equipped item id for [category], or null when nothing is equipped.
  String? equippedId(ShopCategory category) => _equippedIds[category];

  /// Unmodifiable owned id set (catalog ids only).
  Set<String> get ownedIds => Set.unmodifiable(_ownedIds);

  /// Buys [id] for [overridePrice], or its catalog price. Does not auto-equip.
  Future<ShopBuyResult> buyItem(String id, {int? overridePrice}) async {
    final item = ShopCatalog.byId(id);
    if (item == null) return ShopBuyResult.notEnoughLight;
    if (_ownedIds.contains(id)) return ShopBuyResult.alreadyOwned;
    if (userLevel < item.requiredLevel) return ShopBuyResult.levelLocked;
    final price = (overridePrice ?? item.price).clamp(0, 1 << 30);
    if (gold < price) return ShopBuyResult.notEnoughLight;

    _ownedIds.add(id);
    await spendGold(price);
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

    _weaponLevels
      ..clear()
      ..addAll(
        _decodeWeaponLevels(readString(prefs, StorageKeys.shopWeaponLevels)),
      );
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
    await prefs.setString(
      StorageKeys.shopWeaponLevels,
      jsonEncode(_weaponLevels),
    );
  }

  Map<String, int> _decodeWeaponLevels(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, int>{};
      for (final entry in map.entries) {
        final item = ShopCatalog.byId(entry.key);
        final level = entry.value;
        if (item == null || item.category != ShopCategory.weapon) continue;
        if (level is! int) continue;
        result[entry.key] = level.clamp(1, maxWeaponLevel);
      }
      return result;
    } catch (e) {
      debugPrint('Ignoring broken ${StorageKeys.shopWeaponLevels}: $e');
      return {};
    }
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
