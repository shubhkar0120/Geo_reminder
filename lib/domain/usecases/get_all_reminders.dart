// get_all_reminders.dart – Use Case
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';

/// Returns every [Reminder] stored locally, newest first.
class GetAllReminders {
  const GetAllReminders(this._repository);
  final ReminderRepository _repository;

  Future<List<Reminder>> call() => _repository.getAllReminders();
}
