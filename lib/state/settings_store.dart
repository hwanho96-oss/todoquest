import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage_keys.dart';

/// Language, reminder and sound preferences stored in SharedPreferences.
mixin SettingsStore on ChangeNotifier {
  static const supportedLocaleCodes = {'ko', 'en', 'ja', 'zh'};

  /// Default reminder hour when none has been saved.
  static const int defaultReminderHour = 9;

  /// Default reminder minute when none has been saved.
  static const int defaultReminderMinute = 0;

  String? _localeCode;
  bool _reminderEnabled = false;
  int _reminderHour = defaultReminderHour;
  int _reminderMinute = defaultReminderMinute;
  bool _sfxEnabled = true;

  /// Selected language code, or null to follow the system language.
  String? get localeCode => _localeCode;

  /// Whether the daily reminder is turned on.
  bool get reminderEnabled => _reminderEnabled;

  /// Hour of the daily reminder.
  int get reminderHour => _reminderHour;

  /// Minute of the daily reminder.
  int get reminderMinute => _reminderMinute;

  /// Whether sound effects are turned on.
  bool get sfxEnabled => _sfxEnabled;

  /// Restores settings from [prefs], falling back to defaults.
  void loadSettings(SharedPreferences prefs) {
    final code = readString(prefs, StorageKeys.localeCode);
    _localeCode = supportedLocaleCodes.contains(code) ? code : null;
    _reminderEnabled = readBool(prefs, StorageKeys.reminderEnabled) ?? false;
    final hour = readInt(prefs, StorageKeys.reminderHour);
    _reminderHour = hour != null && hour >= 0 && hour <= 23
        ? hour
        : defaultReminderHour;
    final minute = readInt(prefs, StorageKeys.reminderMinute);
    _reminderMinute = minute != null && minute >= 0 && minute <= 59
        ? minute
        : defaultReminderMinute;
    _sfxEnabled = readBool(prefs, StorageKeys.sfxEnabled) ?? true;
  }

  Future<SharedPreferences> _settingsPrefs() => SharedPreferences.getInstance();

  /// Saves [code] as the app language; null follows the system language.
  Future<void> setLocaleCode(String? code) async {
    final next = supportedLocaleCodes.contains(code) ? code : null;
    if (_localeCode != next) {
      _localeCode = next;
      notifyListeners();
    }
    final prefs = await _settingsPrefs();
    if (next == null) {
      await prefs.remove(StorageKeys.localeCode);
    } else {
      await prefs.setString(StorageKeys.localeCode, next);
    }
  }

  /// Saves whether the daily reminder is enabled.
  Future<void> setReminderEnabled(bool value) async {
    if (_reminderEnabled != value) {
      _reminderEnabled = value;
      notifyListeners();
    }
    final prefs = await _settingsPrefs();
    await prefs.setBool(StorageKeys.reminderEnabled, value);
  }

  /// Saves the daily reminder time.
  Future<void> setReminderTime(int hour, int minute) async {
    final nextHour = hour.clamp(0, 23);
    final nextMinute = minute.clamp(0, 59);
    if (_reminderHour != nextHour || _reminderMinute != nextMinute) {
      _reminderHour = nextHour;
      _reminderMinute = nextMinute;
      notifyListeners();
    }
    final prefs = await _settingsPrefs();
    await prefs.setInt(StorageKeys.reminderHour, nextHour);
    await prefs.setInt(StorageKeys.reminderMinute, nextMinute);
  }

  /// Saves whether sound effects are enabled.
  Future<void> setSfxEnabled(bool value) async {
    if (_sfxEnabled != value) {
      _sfxEnabled = value;
      notifyListeners();
    }
    final prefs = await _settingsPrefs();
    await prefs.setBool(StorageKeys.sfxEnabled, value);
  }
}
