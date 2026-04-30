// ─────────────────────────────────────────────────────────────────────────────
// local_datasource.dart
// Hive box operations – the only place raw Hive calls are made.
// Also handles model ↔ entity mapping so the rest of the app never touches
// HiveObject directly.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/reminder.dart';
import '../models/reminder_model.dart';

/// Provides raw CRUD operations against the Hive reminder box.
class LocalDataSource {
  /// Returns the open Hive box.  Assumes [Hive.initFlutter()] has already
  /// been called in [main.dart] and the box has been opened.
  Box<ReminderModel> get _box =>
      Hive.box<ReminderModel>(AppConstants.reminderBoxName);

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Returns all reminders from the box, sorted by [createdAt] descending.
  List<Reminder> getAll() {
    final models = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return models.map(_toEntity).toList();
  }

  /// Returns the reminder with the given [id], or [null].
  Reminder? getById(String id) {
    final model = _box.get(id);
    return model != null ? _toEntity(model) : null;
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Inserts a new [reminder]; key = reminder.id for fast lookup.
  Future<void> insert(Reminder reminder) async {
    await _box.put(reminder.id, _toModel(reminder));
  }

  /// Replaces an existing reminder identified by [reminder.id].
  Future<void> update(Reminder reminder) async {
    await _box.put(reminder.id, _toModel(reminder));
  }

  /// Removes the reminder with [id] from the box.
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  // ── Mapping helpers ───────────────────────────────────────────────────────

  /// [ReminderModel] → [Reminder] (data → domain).
  Reminder _toEntity(ReminderModel m) => Reminder(
        id:           m.id,
        title:        m.title,
        description:  m.description,
        latitude:     m.latitude,
        longitude:    m.longitude,
        radius:       m.radius,
        isActive:     m.isActive,
        isTriggered:  m.isTriggered,
        repeatType:   m.repeatType,
        createdAt:    m.createdAt,
        locationName: m.locationName,
      );

  /// [Reminder] → [ReminderModel] (domain → data).
  ReminderModel _toModel(Reminder r) => ReminderModel.create(
        id:           r.id,
        title:        r.title,
        description:  r.description,
        latitude:     r.latitude,
        longitude:    r.longitude,
        radius:       r.radius,
        isActive:     r.isActive,
        isTriggered:  r.isTriggered,
        repeatType:   r.repeatType,
        createdAt:    r.createdAt,
        locationName: r.locationName,
      );
}
