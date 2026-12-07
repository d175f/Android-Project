import 'package:material_ui/material_ui.dart';

import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    required JsonStorageService storage,
    ThemeMode initialMode = ThemeMode.light,
  }) : _storage = storage,
       _themeMode = initialMode;

  final JsonStorageService _storage;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  static Future<ThemeMode> loadSavedMode(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.settingsFile);
    if (json is Map<String, dynamic> && json['themeMode'] == 'dark') {
      return ThemeMode.dark;
    }
    return ThemeMode.light;
  }

  Future<void> setDarkMode(bool dark) async {
    final ThemeMode newMode = dark ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _themeMode) return;
    _themeMode = newMode;
    notifyListeners();
    await _storage.write(AppConstants.settingsFile, <String, dynamic>{
      'themeMode': dark ? 'dark' : 'light',
    });
  }

  Future<void> toggle() => setDarkMode(!isDark);
}
