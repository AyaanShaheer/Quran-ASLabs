// Unit tests for AppSettings + SettingsRepository persistence.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_sunnah_companion/features/settings/data/settings_repository.dart';
import 'package:quran_sunnah_companion/features/settings/domain/app_settings.dart';

void main() {
  group('AppSettings.fromJson', () {
    test('unknown values fall back to defaults and sizes clamp', () {
      final settings = AppSettings.fromJson({
        'themeMode': 'bogus',
        'localeCode': 'fr',
        'arabicFontSize': 999,
        'translationFontSize': 1,
        'dailyGoalAyahs': -5,
      });

      const defaults = AppSettings.defaults();
      expect(settings.themeMode, defaults.themeMode);
      expect(settings.localeCode, 'en');
      expect(settings.arabicFontSize, 56);
      expect(settings.translationFontSize, 12);
      expect(settings.dailyGoalAyahs, 0);
    });

    test('round-trips through toJson', () {
      const original = AppSettings(
        themeMode: ThemeMode.dark,
        localeCode: 'ur',
        arabicFontSize: 36,
        translationFontSize: 18,
        dailyGoalAyahs: 25,
      );
      expect(AppSettings.fromJson(original.toJson()), original);
    });
  });

  group('SettingsRepository', () {
    test('save then load returns the same settings', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);

      // Fresh install: defaults.
      expect(repo.load(), const AppSettings.defaults());

      const custom = AppSettings(
        themeMode: ThemeMode.light,
        localeCode: 'ur',
        arabicFontSize: 28,
        translationFontSize: 15,
        dailyGoalAyahs: 5,
        selectedTranslationCode: 'ur',
        selectedReciterId: 'ar.husary',
        arabicOnlyReading: true,
        isWarmTheme: true,
      );
      await repo.save(custom);
      expect(repo.load(), custom);
    });

    test('corrupt stored value falls back to defaults', () async {
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': 'not json {{{',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(SettingsRepository(prefs).load(), const AppSettings.defaults());
    });
  });
}
