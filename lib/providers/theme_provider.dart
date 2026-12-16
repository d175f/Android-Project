import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    required JsonStorageService storage,
    ThemeMode initialMode = ThemeMode.light,
    User initialUser = User.empty,
  }) : _storage = storage,
       _themeMode = initialMode,
       _user = initialUser;

  final JsonStorageService _storage;
  ThemeMode _themeMode;
  User _user;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  User get user => _user;

  Future<void> setDarkMode(bool dark) async {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _storage.write(AppConstants.settingsFile, <String, dynamic>{
      'themeMode': dark ? 'dark' : 'light',
    });
  }

  Future<void> updateName(String name) async {
    _user = User(name: name.trim());
    notifyListeners();
    await _storage.write(AppConstants.userFile, _user.toJson());
  }

  static Future<ThemeMode> loadSavedMode(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.settingsFile);
    if (json is Map<String, dynamic> && json['themeMode'] == 'dark') {
      return ThemeMode.dark;
    }
    return ThemeMode.light;
  }

  static Future<User> loadUser(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.userFile);
    if (json is Map<String, dynamic>) return User.fromJson(json);
    return User.empty;
  }
}
