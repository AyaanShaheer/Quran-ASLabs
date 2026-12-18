/// Centralised application configuration.
///
/// Branding lives here only — never hardcode the product name in screens
/// (see AGENTS.md). Platform manifests carry their own display label.
abstract final class AppConfig {
  static const String appName = 'Quran & Sunnah Companion';

  /// Must stay in sync with `version:` in pubspec.yaml.
  static const String appVersion = '1.0.0+3';

  static const String applicationId = 'com.quranandsunnah.companion';

  /// Daily reading goal default (user-changeable preference, ayahs/day).
  static const int defaultDailyGoalAyahs = 10;

  static const double defaultArabicFontSize = 30;
  static const double defaultTranslationFontSize = 16;
}
