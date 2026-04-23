import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  static const String _key = 'dark_mode';

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool(_key) ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Theme load error: $e');
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners(); // ✅ Update UI immediately
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, _isDarkMode);
    } catch (e) {
      debugPrint('Theme save error: $e');
    }
  }
}
