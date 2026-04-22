import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  static const _key = 'theme_mode';

  ThemeMode get themeMode => _themeMode;

  /// Returns true if the effective mode is dark, taking system preference
  /// into account when [themeMode] is [ThemeMode.system].
  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.dark) return true;
    if (_themeMode == ThemeMode.light) return false;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  ThemeProvider() {
    _loadFromPrefs();
  }

  void toggleTheme(bool toDark) async {
    _themeMode = toDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, toDark ? 1 : 0);
  }

  void _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(_key);
    if (saved != null) {
      _themeMode = saved == 1 ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }
}
