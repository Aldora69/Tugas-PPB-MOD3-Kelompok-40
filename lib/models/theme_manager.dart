import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  ThemeManager._private();
  static final ThemeManager instance = ThemeManager._private();

  static const _key = 'dark_mode';
  final ValueNotifier<bool> isDark = ValueNotifier<bool>(false);
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final v = _prefs!.getBool(_key) ?? false;
    isDark.value = v;
  }

  Future<void> toggle() async {
    isDark.value = !isDark.value;
    if (_prefs != null) await _prefs!.setBool(_key, isDark.value);
  }
}
