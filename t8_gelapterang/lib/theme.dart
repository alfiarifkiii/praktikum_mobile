import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _userName = '';

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String get userName => _userName;

  static const _themeKey = 'theme_key';
  static const _userNameKey = 'user_name_key';

  ThemeProvider() {
    _loadData();
  }

  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Memuat tema yang tersimpan
    final isDark = prefs.getBool(_themeKey) ?? false;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    // Memuat nama pengguna yang tersimpan
    _userName = prefs.getString(_userNameKey) ?? '';

    notifyListeners();
  }

  void toggleTheme(bool isOn) async {
    _themeMode = isOn ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isOn);
  }

  void saveUserName(String name) async {
    _userName = name.trim();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, _userName);
  }
}
