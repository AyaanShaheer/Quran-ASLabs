import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../domain/prayer_models.dart';

/// Prayer-time and Qibla calculations (fully offline, pure computation
/// via adhan_dart — a Dart port of the well-known adhan algorithm).
abstract final class PrayerService {
  /// Selectable calculation methods: (settings key, English label).
  static const List<(String, String)> methodOptions = [
    ('muslimWorldLeague', 'Muslim World League'),
    ('karachi', 'Karachi (Univ. of Islamic Sciences)'),
    ('egyptian', 'Egyptian General Authority'),
    ('ummAlQura', 'Umm al-Qura, Makkah'),
    ('dubai', 'Dubai'),
    ('qatar', 'Qatar'),
    ('kuwait', 'Kuwait'),
    ('moonsightingCommittee', 'Moonsighting Committee'),
    ('northAmerica', 'North America (ISNA)'),
    ('turkiye', 'Türkiye (Diyanet)'),
    ('singapore', 'Singapore'),
    ('tehran', 'Tehran'),
  ];

  static adhan.CalculationParameters parametersFor(
    String methodKey,
    String madhabKey,
  ) {
    final params = switch (methodKey) {
      'karachi' => adhan.CalculationMethodParameters.karachi(),
      'egyptian' => adhan.CalculationMethodParameters.egyptian(),
      'ummAlQura' => adhan.CalculationMethodParameters.ummAlQura(),
      'dubai' => adhan.CalculationMethodParameters.dubai(),
      'qatar' => adhan.CalculationMethodParameters.qatar(),
      'kuwait' => adhan.CalculationMethodParameters.kuwait(),
      'moonsightingCommittee' =>
        adhan.CalculationMethodParameters.moonsightingCommittee(),
      'northAmerica' => adhan.CalculationMethodParameters.northAmerica(),
      'turkiye' => adhan.CalculationMethodParameters.turkiye(),
      'singapore' => adhan.CalculationMethodParameters.singapore(),
      'tehran' => adhan.CalculationMethodParameters.tehran(),
      _ => adhan.CalculationMethodParameters.muslimWorldLeague(),
    };
    params.madhab = madhabKey == 'shafi'
        ? adhan.Madhab.shafi
        : adhan.Madhab.hanafi;
    return params;
  }

  /// Computes today's schedule for [dateLocal]'s calendar day.
  /// [now] defaults to the current instant (injectable for tests).
  static PrayerDayTimes compute({
    required double latitude,
    required double longitude,
    required DateTime dateLocal,
    required String methodKey,
    required String madhabKey,
    DateTime? now,
  }) {
    final instant = now ?? DateTime.now();
    final params = parametersFor(methodKey, madhabKey);
    final times = adhan.PrayerTimes(
      date: DateTime.utc(dateLocal.year, dateLocal.month, dateLocal.day),
      coordinates: adhan.Coordinates(latitude, longitude),
      calculationParameters: params,
      precision: true,
    );
    DateTime local(DateTime utc) => utc.toLocal();

    final ordered = <(String, DateTime)>[
      ('fajr', local(times.fajr)),
      ('sunrise', local(times.sunrise)),
      ('dhuhr', local(times.dhuhr)),
      ('asr', local(times.asr)),
      ('maghrib', local(times.maghrib)),
      ('isha', local(times.isha)),
    ];
    final fajrAfter = local(times.fajrAfter);

    var currentKey = 'isha';
    var nextKey = 'fajr';
    var nextTime = fajrAfter;
    for (var i = 0; i < ordered.length; i++) {
      final (key, time) = ordered[i];
      if (instant.isAfter(time) || instant.isAtSameMomentAs(time)) {
        currentKey = key;
      }
      if (time.isAfter(instant)) {
        nextKey = key;
        nextTime = time;
        break;
      }
    }
    return PrayerDayTimes(
      date: DateTime(dateLocal.year, dateLocal.month, dateLocal.day),
      fajr: ordered[0].$2,
      sunrise: ordered[1].$2,
      dhuhr: ordered[2].$2,
      asr: ordered[3].$2,
      maghrib: ordered[4].$2,
      isha: ordered[5].$2,
      currentKey: currentKey,
      nextKey: nextKey,
      nextTime: nextTime,
    );
  }

  /// Qibla bearing in degrees clockwise from true north.
  static double qiblaBearing(double latitude, double longitude) =>
      adhan.Qibla.qibla(adhan.Coordinates(latitude, longitude));

  /// Rough Pakistan bounding box used only to suggest the Karachi method
  /// when none was explicitly chosen (never overrides a user choice).
  static bool isLikelyPakistan(double latitude, double longitude) =>
      latitude >= 23.5 &&
      latitude <= 37.5 &&
      longitude >= 60.5 &&
      longitude <= 78;
}
