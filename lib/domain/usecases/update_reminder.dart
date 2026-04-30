// update_reminder.dart – Use Case
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';

/// Overwrites an existing [Reminder].
class UpdateReminder {
  const UpdateReminder(this._repository);
  final ReminderRepository _repository;

  Future<void> call(Reminder reminder) => _repository.updateReminder(reminder);
}
