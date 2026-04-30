// ─────────────────────────────────────────────────────────────────────────────
// reminder_event.dart
// All events that [ReminderBloc] can process.
// ─────────────────────────────────────────────────────────────────────────────

part of 'reminder_bloc.dart';

/// Base event class for the reminder feature.
abstract class ReminderEvent extends Equatable {
  const ReminderEvent();

  @override
  List<Object?> get props => [];
}

/// Triggers an initial load of all reminders from Hive.
class LoadReminders extends ReminderEvent {
  const LoadReminders();
}

/// Persists a new reminder and re-registers geofences.
class AddReminderEvent extends ReminderEvent {
  const AddReminderEvent(this.reminder);
  final Reminder reminder;

  @override
  List<Object?> get props => [reminder];
}

/// Updates an existing reminder in Hive.
class UpdateReminderEvent extends ReminderEvent {
  const UpdateReminderEvent(this.reminder);
  final Reminder reminder;

  @override
  List<Object?> get props => [reminder];
}

/// Deletes a reminder from Hive and unregisters its geofence.
class DeleteReminderEvent extends ReminderEvent {
  const DeleteReminderEvent(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Toggles the active state of a reminder.
class ToggleReminderEvent extends ReminderEvent {
  const ToggleReminderEvent(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

/// Applies a filter chip selection to the displayed list.
class FilterRemindersEvent extends ReminderEvent {
  const FilterRemindersEvent(this.filter); // 'all' | 'active' | 'triggered'
  final String filter;

  @override
  List<Object?> get props => [filter];
}
