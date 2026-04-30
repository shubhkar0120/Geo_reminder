// ─────────────────────────────────────────────────────────────────────────────
// location_utils.dart
// Location math helpers.
// Uses latlong2.LatLng — no Google Maps API required.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Static utility class for location calculations and formatting.
class LocationUtils {
  const LocationUtils._();

  // ── Conversions ───────────────────────────────────────────────────────────

  /// Converts a Geolocator [Position] to a latlong2 [LatLng].
  static LatLng positionToLatLng(Position position) =>
      LatLng(position.latitude, position.longitude);

  // ── Distance ──────────────────────────────────────────────────────────────

  /// Returns the Haversine distance in metres between two [LatLng] points.
  static double distanceInMeters(LatLng a, LatLng b) {
    return Geolocator.distanceBetween(
      a.latitude, a.longitude,
      b.latitude, b.longitude,
    );
  }

  /// Returns [true] if [point] is within [radiusMeters] of [center].
  static bool isWithinRadius(LatLng center, LatLng point, double radiusMeters) {
    return distanceInMeters(center, point) <= radiusMeters;
  }

  // ── Formatting ────────────────────────────────────────────────────────────

  /// Formats a radius value (in metres) as a human-readable string.
  ///
  /// Example: 250 → "250 m", 1500 → "1.5 km"
  static String formatRadius(double metres) {
    if (metres >= 1000) {
      return '${(metres / 1000).toStringAsFixed(1)} km';
    }
    return '${metres.toStringAsFixed(0)} m';
  }

  /// Formats lat/lng to a short coordinate string.
  ///
  /// Example: "28.63412°N, 77.21984°E"
  static String formatCoordinates(double lat, double lng) {
    final latStr = '${lat.abs().toStringAsFixed(5)}°${lat >= 0 ? 'N' : 'S'}';
    final lngStr = '${lng.abs().toStringAsFixed(5)}°${lng >= 0 ? 'E' : 'W'}';
    return '$latStr, $lngStr';
  }
}
