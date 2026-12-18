/// Daily prayer schedule computed on-device (adhan_dart). All times are
/// local wall-clock DateTimes.
class PrayerDayTimes {
  const PrayerDayTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.currentKey,
    required this.nextKey,
    required this.nextTime,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  /// One of fajr/sunrise/dhuhr/asr/maghrib/isha ('sunrise' is not a prayer
  /// to offer but marks current period end).
  final String currentKey;
  final String nextKey;
  final DateTime nextTime;

  Duration untilNext(DateTime now) => nextTime.difference(now);

  /// Ordered (key, time) display pairs.
  List<(String, DateTime)> get ordered => [
    ('fajr', fajr),
    ('sunrise', sunrise),
    ('dhuhr', dhuhr),
    ('asr', asr),
    ('maghrib', maghrib),
    ('isha', isha),
  ];
}

enum LocationStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unavailable,
}

class LocationResult {
  const LocationResult(this.status, {this.latitude, this.longitude});

  final LocationStatus status;
  final double? latitude;
  final double? longitude;

  bool get isGranted => status == LocationStatus.granted && latitude != null;
}
