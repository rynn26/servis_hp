import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  static const String _themeKey = 'user_theme_mode';
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

  /// Load theme from persistent storage
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_themeKey);
    if (savedMode == 'dark') {
      themeMode.value = ThemeMode.dark;
    } else if (savedMode == 'light') {
      themeMode.value = ThemeMode.light;
    } else {
      themeMode.value = ThemeMode.system;
    }
  }

  static void toggleTheme(BuildContext context) async {
    final Brightness currentBrightness = Theme.of(context).brightness;
    final prefs = await SharedPreferences.getInstance();
    
    if (currentBrightness == Brightness.dark) {
      themeMode.value = ThemeMode.light;
      await prefs.setString(_themeKey, 'light');
    } else {
      themeMode.value = ThemeMode.dark;
      await prefs.setString(_themeKey, 'dark');
    }
  }

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
}
