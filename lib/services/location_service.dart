// ─────────────────────────────────────────────────────────────────────────────
// location_service.dart
// Geolocator wrapper – provides current position and a stream of updates.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:geolocator/geolocator.dart';

/// Service for obtaining device location using geolocator.
class LocationService {
  /// Returns the current device [Position].
  ///
  /// Throws [LocationServiceDisabledException] if GPS is off.
  /// Throws [PermissionDeniedException] if permissions are not granted.
  Future<Position> getCurrentPosition() async {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// Returns a [Stream] of [Position] updates for live tracking.
  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // minimum distance (metres) before update emitted
      ),
    );
  }

  /// Returns [true] if location services are enabled on the device.
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  /// Returns the current [LocationPermission] status.
  Future<LocationPermission> checkPermission() =>
      Geolocator.checkPermission();

  /// Requests location permission from the OS.
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();
}
