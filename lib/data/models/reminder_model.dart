// ─────────────────────────────────────────────────────────────────────────────
// reminder_model.dart
// Hive-annotated data model for a single reminder.
// Run `flutter pub run build_runner build` after any annotation changes.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:hive/hive.dart';

part 'reminder_model.g.dart';

/// The Hive persistence model for a location-based reminder.
///
/// [typeId] must be unique across all HiveType registrations in the app.
@HiveType(typeId: 0)
class ReminderModel extends HiveObject {
  // Default constructor required by Hive for deserialization.
  ReminderModel();
  /// Unique identifier (UUID v4).
  @HiveField(0)
  late String id;

  /// Short descriptive title shown on reminder cards.
  @HiveField(1)
  late String title;

  /// Optional longer description / notes.
  @HiveField(2)
  late String description;

  /// WGS-84 latitude of the geofence centre.
  @HiveField(3)
  late double latitude;

  /// WGS-84 longitude of the geofence centre.
  @HiveField(4)
  late double longitude;

  /// Geofence radius in metres (50 – 5000).
  @HiveField(5)
  late double radius;

  /// Whether the geofence monitor is currently enabled.
  @HiveField(6)
  late bool isActive;

  /// Whether this reminder has fired at least once.
  @HiveField(7)
  late bool isTriggered;

  /// Repeat schedule: 'once' | 'daily' | 'weekly'.
  @HiveField(8)
  late String repeatType;

  /// Timestamp when this reminder was created.
  @HiveField(9)
  late DateTime createdAt;

  /// Human-readable place name (from reverse-geocoding or Places search).
  @HiveField(10)
  late String locationName;

  // ── Factory constructor ────────────────────────────────────────────────────

  /// Creates a [ReminderModel] from named parameters.
  factory ReminderModel.create({
    required String id,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required double radius,
    bool isActive = true,
    bool isTriggered = false,
    String repeatType = 'once',
    required DateTime createdAt,
    String locationName = '',
  }) {
    return ReminderModel()
      ..id           = id
      ..title        = title
      ..description  = description
      ..latitude     = latitude
      ..longitude    = longitude
      ..radius       = radius
      ..isActive     = isActive
      ..isTriggered  = isTriggered
      ..repeatType   = repeatType
      ..createdAt    = createdAt
      ..locationName = locationName;
  }

  @override
  String toString() => 'ReminderModel(id: $id, title: $title)';
}
