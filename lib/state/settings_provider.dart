import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
    : _themeMode = _readThemeMode(_prefs),
      _notificationsEnabled = _prefs.getBool(_notificationsKey) ?? true;

  final SharedPreferences _prefs;

  static const String _themeModeKey = 'comfygo.settings.themeMode';
  static const String _notificationsKey = 'comfygo.settings.notifications';

  ThemeMode _themeMode;
  bool _notificationsEnabled;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> setDarkMode(bool enabled) async {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _prefs.setString(_themeModeKey, _themeMode.name);
  }

  Future<void> setNotifications(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    await _prefs.setBool(_notificationsKey, enabled);
  }

  static ThemeMode _readThemeMode(SharedPreferences prefs) {
    final stored = prefs.getString(_themeModeKey);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }
}
