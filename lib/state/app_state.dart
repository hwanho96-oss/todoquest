import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/day_clock.dart';
import '../theme/background_palette.dart';

const _prefBackgroundId = 'background_id';

/// Root app state. Screens read the current [BackgroundPalette] from here.
class AppState extends ChangeNotifier {
  AppState({
    SharedPreferences? prefs,
    this.dayClock = const DayClock(),
  }) : _prefs = prefs;

  SharedPreferences? _prefs;
  final DayClock dayClock;

  String _backgroundId = BackgroundPalettes.defaultId;

  String get backgroundId => _backgroundId;

  BackgroundPalette get palette => BackgroundPalettes.resolve(_backgroundId);

  /// Loads persisted preferences. Call once before [runApp] or right after.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _backgroundId =
        _prefs!.getString(_prefBackgroundId) ?? BackgroundPalettes.defaultId;
    notifyListeners();
  }

  Future<void> setBackgroundId(String id) async {
    if (_backgroundId == id) return;
    _backgroundId = id;
    notifyListeners();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_prefBackgroundId, id);
  }
}
