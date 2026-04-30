// ─────────────────────────────────────────────────────────────────────────────
// reminder_state.dart
// All states emitted by [ReminderBloc].
// ─────────────────────────────────────────────────────────────────────────────

part of 'reminder_bloc.dart';

/// Base state class for the reminder feature.
abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any event is dispatched.
class ReminderInitial extends ReminderState {
  const ReminderInitial();
}

/// Emitted while an async operation is in progress.
class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

/// Successfully loaded/filtered list of reminders.
class ReminderLoaded extends ReminderState {
  const ReminderLoaded({
    required this.reminders,
    required this.activeFilter,
  });

  /// The full unfiltered list (used for stats card).
  final List<Reminder> reminders;

  /// Current filter applied to the displayed list: 'all'|'active'|'triggered'.
  final String activeFilter;

  /// Derived: reminders to display after applying [activeFilter].
  List<Reminder> get filtered {
    switch (activeFilter) {
      case 'active':
        return reminders.where((r) => r.isActive && !r.isTriggered).toList();
      case 'triggered':
        return reminders.where((r) => r.isTriggered).toList();
      default:
        return reminders;
    }
  }

  /// Convenience counts for the Stats card.
  int get totalCount     => reminders.length;
  int get activeCount    => reminders.where((r) => r.isActive && !r.isTriggered).length;
  int get triggeredCount => reminders.where((r) => r.isTriggered).length;

  @override
  List<Object?> get props => [reminders, activeFilter];
}

/// Emitted when an unrecoverable error occurs.
class ReminderError extends ReminderState {
  const ReminderError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
