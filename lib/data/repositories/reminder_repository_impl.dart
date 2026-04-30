// ─────────────────────────────────────────────────────────────────────────────
// reminder_repository_impl.dart
// Concrete implementation of [ReminderRepository] backed by Hive via
// [LocalDataSource].  This is the only class that bridges domain ↔ data.
// ─────────────────────────────────────────────────────────────────────────────

import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/local_datasource.dart';

/// Hive-backed implementation of [ReminderRepository].
class ReminderRepositoryImpl implements ReminderRepository {
  const ReminderRepositoryImpl(this._dataSource);

  final LocalDataSource _dataSource;

  @override
  Future<List<Reminder>> getAllReminders() async {
    // Hive reads are synchronous; wrapping in Future for interface conformance.
    return _dataSource.getAll();
  }

  @override
  Future<Reminder?> getReminderById(String id) async {
    return _dataSource.getById(id);
  }

  @override
  Future<void> addReminder(Reminder reminder) async {
    await _dataSource.insert(reminder);
  }

  @override
  Future<void> updateReminder(Reminder reminder) async {
    await _dataSource.update(reminder);
  }

  @override
  Future<void> deleteReminder(String id) async {
    await _dataSource.delete(id);
  }

  @override
  Future<void> toggleReminder(String id) async {
    // Fetch → mutate → persist
    final reminder = _dataSource.getById(id);
    if (reminder == null) return;
    final toggled = reminder.copyWith(isActive: !reminder.isActive);
    await _dataSource.update(toggled);
  }

  @override
  Future<void> markAsTriggered(String id) async {
    final reminder = _dataSource.getById(id);
    if (reminder == null) return;
    final updated = reminder.copyWith(isTriggered: true);
    await _dataSource.update(updated);
  }
}
