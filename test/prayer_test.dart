// Prayer calculation tests against adhan_dart with known coordinates.
// Assertions are structural (ordering, known Qibla bearings), not
// snapshots of external tables.

import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/features/prayer/data/prayer_service.dart';

void main() {
  group('PrayerService.compute', () {
    final makkah = PrayerService.compute(
      latitude: 21.4225,
      longitude: 39.8262,
      dateLocal: DateTime(2026, 12, 18),
      methodKey: 'muslimWorldLeague',
      madhabKey: 'hanafi',
      now: DateTime(2026, 12, 18, 10, 0),
    );

    test('times are strictly ordered within the day', () {
      expect(makkah.fajr.isBefore(makkah.sunrise), isTrue);
      expect(makkah.sunrise.isBefore(makkah.dhuhr), isTrue);
      expect(makkah.dhuhr.isBefore(makkah.asr), isTrue);
      expect(makkah.asr.isBefore(makkah.maghrib), isTrue);
      expect(makkah.maghrib.isBefore(makkah.isha), isTrue);
    });

    test('current/next prayer reflect the injected instant', () {
      // 10:00 in Makkah is after sunrise, before dhuhr.
      expect(makkah.currentKey, 'sunrise');
      expect(makkah.nextKey, 'dhuhr');
      expect(makkah.nextTime, makkah.dhuhr);
      expect(
        makkah.untilNext(DateTime(2026, 12, 18, 10, 0)).isNegative,
        isFalse,
      );
    });

    test('karachi isha (18°) is after MWL isha (17°) for same inputs', () {
      final karachi = PrayerService.compute(
        latitude: 24.8607,
        longitude: 67.0011,
        dateLocal: DateTime(2026, 12, 18),
        methodKey: 'karachi',
        madhabKey: 'hanafi',
        now: DateTime(2026, 12, 18, 10, 0),
      );
      final mwl = PrayerService.compute(
        latitude: 24.8607,
        longitude: 67.0011,
        dateLocal: DateTime(2026, 12, 18),
        methodKey: 'muslimWorldLeague',
        madhabKey: 'hanafi',
        now: DateTime(2026, 12, 18, 10, 0),
      );
      expect(karachi.isha.isAfter(mwl.isha), isTrue);
    });

    test('hanafi asr is later than shafi asr', () {
      final hanafi = PrayerService.compute(
        latitude: 24.8607,
        longitude: 67.0011,
        dateLocal: DateTime(2026, 12, 18),
        methodKey: 'karachi',
        madhabKey: 'hanafi',
        now: DateTime(2026, 12, 18, 10, 0),
      );
      final shafi = PrayerService.compute(
        latitude: 24.8607,
        longitude: 67.0011,
        dateLocal: DateTime(2026, 12, 18),
        methodKey: 'karachi',
        madhabKey: 'shafi',
        now: DateTime(2026, 12, 18, 10, 0),
      );
      expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    });
  });

  group('Qibla bearing', () {
    test('London bearing is roughly 119 degrees', () {
      final bearing = PrayerService.qiblaBearing(51.5074, -0.1278);
      expect(bearing, inInclusiveRange(115, 124));
    });

    test('Makkah bearing from Karachi is roughly 268 degrees', () {
      final bearing = PrayerService.qiblaBearing(24.8607, 67.0011);
      expect(bearing, inInclusiveRange(263, 273));
    });
  });

  test('Pakistan detector bounds', () {
    expect(PrayerService.isLikelyPakistan(24.86, 67.0), isTrue);
    expect(PrayerService.isLikelyPakistan(51.5, -0.12), isFalse);
    expect(PrayerService.isLikelyPakistan(21.42, 39.82), isFalse);
  });
}
