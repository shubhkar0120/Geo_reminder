// delete_reminder.dart – Use Case
import '../../domain/repositories/reminder_repository.dart';

/// Permanently removes a [Reminder] by its [id].
class DeleteReminder {
  const DeleteReminder(this._repository);
  final ReminderRepository _repository;

  Future<void> call(String id) => _repository.deleteReminder(id);
}
