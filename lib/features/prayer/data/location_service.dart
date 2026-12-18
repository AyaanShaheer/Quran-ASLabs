import 'package:geolocator/geolocator.dart';

import '../domain/prayer_models.dart';

/// Device location via Geolocator with full permission-state handling.
/// Returns typed results instead of throwing for expected conditions
/// (denied permission, location services off, timeout).
///
/// Acquisition tries the standard (Fused) provider first, then falls back
/// to the platform LocationManager (`forceLocationManager`) — needed on
/// AOSP emulator images without Play services, where Fused fixes can
/// time out despite a mock GPS position being present.
class DeviceLocationService {
  Future<LocationResult> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationStatus.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationStatus.deniedForever);
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(LocationStatus.denied);
      }
      try {
        return await _get(
          const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 15),
          ),
        );
      } catch (_) {
        return await _get(
          AndroidSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 20),
            forceLocationManager: true,
          ),
        );
      }
    } catch (_) {
      return const LocationResult(LocationStatus.unavailable);
    }
  }

  Future<LocationResult> _get(LocationSettings settings) async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: settings,
    );
    return LocationResult(
      LocationStatus.granted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
