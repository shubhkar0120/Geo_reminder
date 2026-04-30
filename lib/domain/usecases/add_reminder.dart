// add_reminder.dart – Use Case
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';

/// Persists a new [Reminder] to the local store.
class AddReminder {
  const AddReminder(this._repository);
  final ReminderRepository _repository;

  Future<void> call(Reminder reminder) => _repository.addReminder(reminder);
}
