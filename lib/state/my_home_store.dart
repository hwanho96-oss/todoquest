import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/my_home_furniture.dart';
import 'storage_keys.dart';

/// My Home furniture placement and room theme, stored under
/// [StorageKeys.myHomeState].
mixin MyHomeStore on ChangeNotifier {
  /// Null until [AppState.init]; saves are skipped before that.
  SharedPreferences? get storagePrefs;

  List<MyHomeFurniture> _furniture = MyHomeFurniture.defaultCatalog();
  String _roomThemeId = MyHomeFurniture.warmWood;

  /// All catalog furniture, including items that are not placed.
  List<MyHomeFurniture> get myHomeFurniture => List.unmodifiable(_furniture);

  /// Furniture currently standing on the room floor.
  List<MyHomeFurniture> get placedFurniture =>
      List.unmodifiable(_furniture.where((item) => item.placed));

  /// Selected room background theme id.
  String get myHomeThemeId => _roomThemeId;

  MyHomeFurniture? furnitureById(String id) {
    for (final item in _furniture) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Loads saved furniture and theme. Missing data keeps first-launch defaults.
  void loadMyHome(SharedPreferences prefs) {
    _furniture = MyHomeFurniture.defaultCatalog();
    _roomThemeId = MyHomeFurniture.warmWood;
    final raw = readString(prefs, StorageKeys.myHomeState);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final theme = decoded['theme'];
      if (theme is String && MyHomeFurniture.themeIds.contains(theme)) {
        _roomThemeId = theme;
      }
      final list = decoded['furniture'];
      if (list is! List) return;
      final saved = <String, MyHomeFurniture>{};
      for (final entry in list) {
        if (entry is! Map<String, dynamic>) continue;
        final item = MyHomeFurniture.fromJson(entry);
        if (item != null) saved[item.id] = item;
      }
      // Catalog items missing from older saves, including wardrobe, lamp,
      // and weapon rack,
      // are restored from their defaults.
      _furniture = [
        for (final item in MyHomeFurniture.defaultCatalog())
          saved[item.id] ?? item,
      ];
    } catch (e) {
      debugPrint('Ignoring broken my home state: $e');
    }
  }

  /// Places [id] on the floor or puts it back in the drawer.
  Future<void> toggleFurniturePlaced(String id) async {
    final index = _furniture.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final item = _furniture[index];
    _furniture = [..._furniture]..[index] = item.copyWith(placed: !item.placed);
    notifyListeners();
    await _saveMyHome();
  }

  /// Moves [id] to ([u], [v]), clamped to `0.08 ~ 0.92`, and saves it.
  Future<void> moveFurniture(String id, double u, double v) async {
    final index = _furniture.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _furniture = [..._furniture]
      ..[index] = _furniture[index].copyWith(
        u: MyHomeFurniture.clampCoord(u),
        v: MyHomeFurniture.clampCoord(v),
      );
    notifyListeners();
    await _saveMyHome();
  }

  /// Selects a room theme from [MyHomeFurniture.themeIds] and saves it.
  Future<void> setMyHomeTheme(String id) async {
    if (!MyHomeFurniture.themeIds.contains(id) || id == _roomThemeId) return;
    _roomThemeId = id;
    notifyListeners();
    await _saveMyHome();
  }

  Future<void> _saveMyHome() async {
    final prefs = storagePrefs;
    if (prefs == null) return;
    await prefs.setString(
      StorageKeys.myHomeState,
      jsonEncode({
        'theme': _roomThemeId,
        'furniture': [for (final item in _furniture) item.toJson()],
      }),
    );
  }
}
