import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

/// Persists [AppSettings] in on-device SharedPreferences.
/// Keys are namespaced and versioned (`v1`) so future settings can migrate.
class SettingsRepository {
  SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String _key = 'app_settings_v1';

  AppSettings load() {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return const AppSettings.defaults();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } on FormatException {
      // Corrupt value: fall back to defaults rather than crash on launch.
    }
    return const AppSettings.defaults();
  }

  Future<void> save(AppSettings settings) async {
    await _preferences.setString(_key, jsonEncode(settings.toJson()));
  }
}
