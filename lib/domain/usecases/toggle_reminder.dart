// toggle_reminder.dart – Use Case
import '../../domain/repositories/reminder_repository.dart';

/// Flips the active flag of the reminder with [id].
class ToggleReminder {
  const ToggleReminder(this._repository);
  final ReminderRepository _repository;

  Future<void> call(String id) => _repository.toggleReminder(id);
}
