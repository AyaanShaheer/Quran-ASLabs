import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/presentation/settings_providers.dart';
import '../data/location_service.dart';
import '../data/prayer_service.dart';
import '../domain/prayer_models.dart';

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => DeviceLocationService(),
);

/// Today's schedule from saved location + settings (null until location
/// is available). Recomputed when settings change.
final prayerDayProvider = Provider<PrayerDayTimes?>((ref) {
  final settings = ref.watch(appSettingsProvider);
  final lat = settings.latitude;
  final lng = settings.longitude;
  if (lat == null || lng == null) return null;
  return PrayerService.compute(
    latitude: lat,
    longitude: lng,
    dateLocal: DateTime.now(),
    methodKey: settings.prayerMethod,
    madhabKey: settings.madhab,
  );
});

final qiblaBearingProvider = Provider<double?>((ref) {
  final settings = ref.watch(appSettingsProvider);
  final lat = settings.latitude;
  final lng = settings.longitude;
  if (lat == null || lng == null) return null;
  return PrayerService.qiblaBearing(lat, lng);
});

/// Fetches the device location, persists it, and (only when the user has
/// never chosen a method) suggests the Karachi method inside Pakistan.
/// Returns the typed result so callers can show the right message.
Future<LocationResult> fetchAndSaveLocation(WidgetRef ref) async {
  final result = await ref
      .read(deviceLocationServiceProvider)
      .currentPosition();
  if (result.isGranted) {
    final latitude = result.latitude!;
    final longitude = result.longitude!;
    final notifier = ref.read(appSettingsProvider.notifier);
    await notifier.setLocation(latitude, longitude);
    final settings = ref.read(appSettingsProvider);
    if (!settings.prayerMethodCustomized &&
        PrayerService.isLikelyPakistan(latitude, longitude)) {
      await notifier.setPrayerMethod('karachi', customized: false);
    }
  }
  return result;
}
