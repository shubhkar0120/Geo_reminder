// ─────────────────────────────────────────────────────────────────────────────
// reminder_repository.dart  (Domain – Abstract Interface)
// Defines the contract that the data layer must fulfil.
// BLoCs and use-cases depend ONLY on this abstract class, not on the
// concrete Hive implementation, keeping domain infrastructure-free.
// ─────────────────────────────────────────────────────────────────────────────

import '../entities/reminder.dart';

/// Abstract repository interface for reminder CRUD operations.
abstract class ReminderRepository {
  /// Returns all stored reminders, unfiltered.
  Future<List<Reminder>> getAllReminders();

  /// Returns a single reminder by [id], or [null] if not found.
  Future<Reminder?> getReminderById(String id);

  /// Persists a new [reminder] to the local store.
  Future<void> addReminder(Reminder reminder);

  /// Overwrites the stored reminder matching [reminder.id].
  Future<void> updateReminder(Reminder reminder);

  /// Permanently removes the reminder with [id].
  Future<void> deleteReminder(String id);

  /// Flips the [Reminder.isActive] flag for the given [id].
  Future<void> toggleReminder(String id);

  /// Marks a reminder as triggered (sets [Reminder.isTriggered] = true).
  Future<void> markAsTriggered(String id);
}
