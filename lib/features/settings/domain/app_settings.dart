import 'package:material_ui/material_ui.dart';

import '../../../app/configuration/app_config.dart';

/// Immutable user settings. Persisted locally only (see SettingsRepository);
/// never transmitted anywhere.
@immutable
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.localeCode,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.dailyGoalAyahs,
    this.selectedTranslationCode = 'en',
    this.selectedReciterId = 'ar.alafasy',
    this.arabicOnlyReading = false,
    this.isWarmTheme = false,
    this.latitude,
    this.longitude,
    this.prayerMethod = 'muslimWorldLeague',
    this.prayerMethodCustomized = false,
    this.madhab = 'hanafi',
  });

  const AppSettings.defaults()
    : themeMode = ThemeMode.system,
      localeCode = 'en',
      arabicFontSize = AppConfig.defaultArabicFontSize,
      translationFontSize = AppConfig.defaultTranslationFontSize,
      dailyGoalAyahs = AppConfig.defaultDailyGoalAyahs,
      selectedTranslationCode = 'en',
      selectedReciterId = 'ar.alafasy',
      arabicOnlyReading = false,
      isWarmTheme = false,
      latitude = null,
      longitude = null,
      prayerMethod = 'muslimWorldLeague',
      prayerMethodCustomized = false,
      madhab = 'hanafi';

  final ThemeMode themeMode;
  final String localeCode;
  final double arabicFontSize;
  final double translationFontSize;
  final int dailyGoalAyahs;

  /// 'en' | 'ur' — which translation the reader shows.
  final String selectedTranslationCode;

  /// Islamic Network CDN edition identifier (see ReciterCatalog).
  final String selectedReciterId;

  /// Reader shows Arabic only (no translation block).
  final bool arabicOnlyReading;

  /// Warm parchment reading theme (overrides light/dark when on).
  final bool isWarmTheme;

  /// Last known device location for prayer times/Qibla (null until granted).
  final double? latitude;
  final double? longitude;

  /// adhan_dart CalculationMethodParameters factory key (see PrayerService).
  final String prayerMethod;

  /// True once the user explicitly picks a method (disables auto-defaults).
  final bool prayerMethodCustomized;

  /// 'hanafi' | 'shafi' (Asr calculation).
  final String madhab;

  bool get hasLocation => latitude != null && longitude != null;

  AppSettings copyWithLocation(double lat, double lng) =>
      copyWith(latitude: lat, longitude: lng);

  Locale get locale => Locale(localeCode);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    double? arabicFontSize,
    double? translationFontSize,
    int? dailyGoalAyahs,
    String? selectedTranslationCode,
    String? selectedReciterId,
    bool? arabicOnlyReading,
    bool? isWarmTheme,
    double? latitude,
    double? longitude,
    String? prayerMethod,
    bool? prayerMethodCustomized,
    String? madhab,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      dailyGoalAyahs: dailyGoalAyahs ?? this.dailyGoalAyahs,
      selectedTranslationCode:
          selectedTranslationCode ?? this.selectedTranslationCode,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      arabicOnlyReading: arabicOnlyReading ?? this.arabicOnlyReading,
      isWarmTheme: isWarmTheme ?? this.isWarmTheme,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      prayerMethod: prayerMethod ?? this.prayerMethod,
      prayerMethodCustomized:
          prayerMethodCustomized ?? this.prayerMethodCustomized,
      madhab: madhab ?? this.madhab,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'themeMode': themeMode.name,
      'localeCode': localeCode,
      'arabicFontSize': arabicFontSize,
      'translationFontSize': translationFontSize,
      'dailyGoalAyahs': dailyGoalAyahs,
      'selectedTranslationCode': selectedTranslationCode,
      'selectedReciterId': selectedReciterId,
      'arabicOnlyReading': arabicOnlyReading,
      'isWarmTheme': isWarmTheme,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'prayerMethod': prayerMethod,
      'prayerMethodCustomized': prayerMethodCustomized,
      'madhab': madhab,
    };
  }

  /// Defensive parse: unknown/missing values fall back to defaults.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const defaults = AppSettings.defaults();
    final themeName = json['themeMode'];
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => defaults.themeMode,
    );
    final localeCode = json['localeCode'];
    return AppSettings(
      themeMode: themeMode,
      localeCode: (localeCode == 'ur' || localeCode == 'en')
          ? localeCode! as String
          : defaults.localeCode,
      arabicFontSize: _asDouble(
        json['arabicFontSize'],
        defaults.arabicFontSize,
      ).clamp(18, 56),
      translationFontSize: _asDouble(
        json['translationFontSize'],
        defaults.translationFontSize,
      ).clamp(12, 28),
      dailyGoalAyahs: _asInt(
        json['dailyGoalAyahs'],
        defaults.dailyGoalAyahs,
      ).clamp(0, 500),
      selectedTranslationCode: json['selectedTranslationCode'] == 'ur'
          ? 'ur'
          : 'en',
      selectedReciterId:
          (json['selectedReciterId'] is String &&
              (json['selectedReciterId'] as String).isNotEmpty)
          ? json['selectedReciterId']! as String
          : defaults.selectedReciterId,
      arabicOnlyReading: json['arabicOnlyReading'] == true,
      isWarmTheme: json['isWarmTheme'] == true,
      latitude: _validCoordinate(json['latitude'], -90, 90),
      longitude: _validCoordinate(json['longitude'], -180, 180),
      prayerMethod:
          (json['prayerMethod'] is String &&
              (json['prayerMethod'] as String).isNotEmpty)
          ? json['prayerMethod']! as String
          : defaults.prayerMethod,
      prayerMethodCustomized: json['prayerMethodCustomized'] == true,
      madhab: json['madhab'] == 'shafi' ? 'shafi' : 'hanafi',
    );
  }

  static double _asDouble(Object? value, double fallback) =>
      value is num ? value.toDouble() : fallback;

  static double? _validCoordinate(Object? value, double min, double max) {
    if (value is! num) return null;
    final d = value.toDouble();
    return (d >= min && d <= max) ? d : null;
  }

  static int _asInt(Object? value, int fallback) =>
      value is num ? value.toInt() : fallback;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.localeCode == localeCode &&
      other.arabicFontSize == arabicFontSize &&
      other.translationFontSize == translationFontSize &&
      other.dailyGoalAyahs == dailyGoalAyahs &&
      other.selectedTranslationCode == selectedTranslationCode &&
      other.selectedReciterId == selectedReciterId &&
      other.arabicOnlyReading == arabicOnlyReading &&
      other.isWarmTheme == isWarmTheme &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.prayerMethod == prayerMethod &&
      other.prayerMethodCustomized == prayerMethodCustomized &&
      other.madhab == madhab;

  @override
  int get hashCode => Object.hash(
    themeMode,
    localeCode,
    arabicFontSize,
    translationFontSize,
    dailyGoalAyahs,
    selectedTranslationCode,
    selectedReciterId,
    arabicOnlyReading,
    isWarmTheme,
    latitude,
    longitude,
    prayerMethod,
    prayerMethodCustomized,
    madhab,
  );
}
