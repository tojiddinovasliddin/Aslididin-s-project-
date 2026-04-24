import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_strings.dart';

class AppPreferences {
  static const userNameKey = 'user_name';
  static const appInitializedKey = 'app_initialized';
  static const darkModeKey = 'dark_mode';
  static const languageKey = 'language';
  static const themeColorKey = 'theme_color';
  static const notificationsKey = 'notifications_enabled';
  static const categoriesKey = 'custom_categories';

  static const defaultCategories = [
    'design',
    'development',
    'setup',
    'testing',
    'general',
    'important',
    'personal',
  ];

  static Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  static Future<void> saveUserName(String name) async {
    final prefs = await _prefs;
    await prefs.setString(userNameKey, name);
  }

  static Future<String?> getUserName() async {
    final prefs = await _prefs;
    return prefs.getString(userNameKey);
  }

  static Future<void> setInitialized(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(appInitializedKey, value);
  }

  static Future<bool> isInitialized() async {
    final prefs = await _prefs;
    return prefs.getBool(appInitializedKey) ?? false;
  }

  static Future<void> saveDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(darkModeKey, value);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(darkModeKey) ?? false;
  }

  static Future<void> saveLanguage(String value) async {
    final prefs = await _prefs;
    await prefs.setString(languageKey, value);
  }

  static Future<String> getLanguage() async {
    final prefs = await _prefs;
    return prefs.getString(languageKey) ?? 'en';
  }

  static Future<void> saveThemeColor(Color color) async {
    final prefs = await _prefs;
    await prefs.setInt(themeColorKey, color.toARGB32());
  }

  static Future<Color> getThemeColor() async {
    final prefs = await _prefs;
    final colorValue = prefs.getInt(themeColorKey);
    return colorValue == null ? const Color(0xFF6D4CFF) : Color(colorValue);
  }

  static Future<void> saveNotificationsEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(notificationsKey, value);
  }

  static Future<bool> getNotificationsEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(notificationsKey) ?? true;
  }

  static Future<void> saveCategories(List<String> categories) async {
    final prefs = await _prefs;
    await prefs.setStringList(categoriesKey, categories);
  }

  static Future<List<String>> getCategories() async {
    final prefs = await _prefs;
    final saved = prefs.getStringList(categoriesKey);
    if (saved == null || saved.isEmpty) {
      return List<String>.from(defaultCategories);
    }

    return saved.map((category) {
      final normalized = AppStrings('en').categoryLabelToKey(category.trim());
      return normalized.toLowerCase();
    }).toList();
  }
}
