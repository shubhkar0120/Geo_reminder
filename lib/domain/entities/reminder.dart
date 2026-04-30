// ─────────────────────────────────────────────────────────────────────────────
// reminder.dart  (Domain Entity)
// Pure Dart entity — NO Hive, NO Flutter dependencies.
// This is the object that BLoCs, use-cases, and the UI work with.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';

/// Immutable domain entity representing a single location-based reminder.
class Reminder extends Equatable {
  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.isActive,
    required this.isTriggered,
    required this.repeatType,
    required this.createdAt,
    required this.locationName,
  });

  final String   id;
  final String   title;
  final String   description;
  final double   latitude;
  final double   longitude;
  final double   radius;      // metres
  final bool     isActive;
  final bool     isTriggered;
  final String   repeatType;  // 'once' | 'daily' | 'weekly'
  final DateTime createdAt;
  final String   locationName;

  /// Returns a copy of this [Reminder] with the specified fields replaced.
  Reminder copyWith({
    String?   id,
    String?   title,
    String?   description,
    double?   latitude,
    double?   longitude,
    double?   radius,
    bool?     isActive,
    bool?     isTriggered,
    String?   repeatType,
    DateTime? createdAt,
    String?   locationName,
  }) {
    return Reminder(
      id:           id           ?? this.id,
      title:        title        ?? this.title,
      description:  description  ?? this.description,
      latitude:     latitude     ?? this.latitude,
      longitude:    longitude    ?? this.longitude,
      radius:       radius       ?? this.radius,
      isActive:     isActive     ?? this.isActive,
      isTriggered:  isTriggered  ?? this.isTriggered,
      repeatType:   repeatType   ?? this.repeatType,
      createdAt:    createdAt    ?? this.createdAt,
      locationName: locationName ?? this.locationName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        latitude,
        longitude,
        radius,
        isActive,
        isTriggered,
        repeatType,
        createdAt,
        locationName,
      ];

  @override
  String toString() => 'Reminder(id: $id, title: $title, active: $isActive)';
}
