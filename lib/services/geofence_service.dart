// ─────────────────────────────────────────────────────────────────────────────
// geofence_service.dart
// Background geofence monitoring using the geofence_service package.
// On ENTER events: shows a notification via [NotificationService].
// On EXIT events:  optionally shows a notification (configurable).
// Supports registering / unregistering individual zones at runtime.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:geofence_service/geofence_service.dart' as gf;

import '../domain/entities/reminder.dart';
import 'notification_service.dart';

/// App-level geofence monitoring service.
///
/// Wraps [gf.GeofenceService] (the package) to keep the rest of the app
/// decoupled from the third-party API.
class AppGeofenceService {
  AppGeofenceService(this._notificationService);

  final NotificationService _notificationService;

  /// The underlying package service instance.
  late final gf.GeofenceService _service = gf.GeofenceService.instance.setup(
    interval: 5000,               // polling interval in ms
    accuracy: 100,                // acceptable accuracy in metres
    loiteringDelayMs: 60000,      // time before DWELL fires
    statusChangeDelayMs: 10000,   // debounce for status changes
    useActivityRecognition: true, // skip updates when stationary
    allowMockLocations: false,    // reject mocked GPS in production
  );

  /// Cached list of active [gf.Geofence] objects.
  final List<gf.Geofence> _geofences = [];

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  /// Starts background monitoring.  Call after permissions are granted.
  Future<void> startService() async {
    _service.addGeofenceStatusChangeListener(_onStatusChange);
    await _service.start(_geofences);
    debugPrint('[GeofenceService] started with ${_geofences.length} zones');
  }

  /// Stops background monitoring and clears listeners.
  Future<void> stopService() async {
    await _service.stop();
    _service.removeGeofenceStatusChangeListener(_onStatusChange);
    debugPrint('[GeofenceService] stopped');
  }

  // ── Registration ─────────────────────────────────────────────────────────

  /// Registers all [reminders] as geofence zones.
  /// Clears existing registrations first.
  Future<void> registerAll(List<Reminder> reminders) async {
    _geofences.clear();
    for (final r in reminders) {
      _geofences.add(_toGeofence(r));
    }
    debugPrint('[GeofenceService] registered ${_geofences.length} zones');
  }

  /// Registers a single [reminder] (e.g., after creation / toggle on).
  Future<void> registerSingle(Reminder reminder) async {
    // Avoid duplicates
    _geofences.removeWhere((g) => g.id == reminder.id);
    _geofences.add(_toGeofence(reminder));
    debugPrint('[GeofenceService] registered zone: ${reminder.id}');
  }

  /// Removes the geofence for the given [id] (e.g., delete / toggle off).
  Future<void> unregisterSingle(String id) async {
    _geofences.removeWhere((g) => g.id == id);
    debugPrint('[GeofenceService] unregistered zone: $id');
  }

  // ── Internal Callback ─────────────────────────────────────────────────────

  /// Called by the service whenever a geofence status changes.
  Future<void> _onStatusChange(
    gf.Geofence geofence,
    gf.GeofenceRadius radius,
    gf.GeofenceStatus status,
    gf.Location location,
  ) async {
    debugPrint('[GeofenceService] ${geofence.id} → $status');

    // Only fire notifications on ENTER (and EXIT for exit-type reminders).
    if (status == gf.GeofenceStatus.ENTER) {
      await _notificationService.showNotification(
        reminderId:   geofence.id,
        title:        geofence.data?['title'] as String? ?? 'Reminder',
        locationName: geofence.data?['locationName'] as String? ?? '',
        entered:      true,
      );
    } else if (status == gf.GeofenceStatus.EXIT) {
      // Optionally notify on exit – kept here for completeness.
      debugPrint('[GeofenceService] EXIT: ${geofence.id}');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Converts a [Reminder] domain entity to a [gf.Geofence] object.
  gf.Geofence _toGeofence(Reminder reminder) {
    return gf.Geofence(
      id:        reminder.id,
      latitude:  reminder.latitude,
      longitude: reminder.longitude,
      radius: [
        gf.GeofenceRadius(
          id:     '${reminder.id}_r',
          length: reminder.radius,
        ),
      ],
      // Store extra data for the status-change callback.
      data: {
        'title':        reminder.title,
        'locationName': reminder.locationName,
      },
    );
  }
}
