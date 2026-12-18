import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

/// Provided by `main()` via ProviderScope override with the real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  late final SettingsRepository _repository;

  @override
  AppSettings build() {
    _repository = ref.read(settingsRepositoryProvider);
    return _repository.load();
  }

  Future<void> _update(AppSettings next) async {
    state = next;
    await _repository.save(next);
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setLocaleCode(String code) =>
      _update(state.copyWith(localeCode: code));

  Future<void> setArabicFontSize(double size) =>
      _update(state.copyWith(arabicFontSize: size));

  Future<void> setTranslationFontSize(double size) =>
      _update(state.copyWith(translationFontSize: size));

  Future<void> setDailyGoalAyahs(int goal) =>
      _update(state.copyWith(dailyGoalAyahs: goal.clamp(0, 500)));

  Future<void> setSelectedTranslationCode(String code) => _update(
    state.copyWith(selectedTranslationCode: code == 'ur' ? 'ur' : 'en'),
  );

  Future<void> setSelectedReciterId(String reciterId) =>
      _update(state.copyWith(selectedReciterId: reciterId));

  Future<void> setArabicOnlyReading(bool value) =>
      _update(state.copyWith(arabicOnlyReading: value));

  Future<void> setWarmTheme(bool value) =>
      _update(state.copyWith(isWarmTheme: value));

  Future<void> setLocation(double latitude, double longitude) =>
      _update(state.copyWithLocation(latitude, longitude));

  Future<void> setPrayerMethod(String method, {bool customized = true}) =>
      _update(
        state.copyWith(
          prayerMethod: method,
          prayerMethodCustomized: customized,
        ),
      );

  Future<void> setMadhab(String madhab) =>
      _update(state.copyWith(madhab: madhab == 'shafi' ? 'shafi' : 'hanafi'));
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
