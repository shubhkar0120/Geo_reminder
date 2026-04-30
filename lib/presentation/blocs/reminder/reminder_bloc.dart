// ─────────────────────────────────────────────────────────────────────────────
// reminder_bloc.dart
// Orchestrates all reminder CRUD operations, filter changes, and delegates
// to the service layer for geofence registration.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/usecases/add_reminder.dart';
import '../../../domain/usecases/delete_reminder.dart';
import '../../../domain/usecases/get_all_reminders.dart';
import '../../../domain/usecases/toggle_reminder.dart';
import '../../../domain/usecases/update_reminder.dart';
import '../../../services/geofence_service.dart' as geo;

part 'reminder_event.dart';
part 'reminder_state.dart';

/// BLoC responsible for all reminder-related state changes.
class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  ReminderBloc({
    required GetAllReminders getAllReminders,
    required AddReminder addReminder,
    required UpdateReminder updateReminder,
    required DeleteReminder deleteReminder,
    required ToggleReminder toggleReminder,
    required geo.AppGeofenceService geofenceService,
  })  : _getAll     = getAllReminders,
        _add        = addReminder,
        _update     = updateReminder,
        _delete     = deleteReminder,
        _toggle     = toggleReminder,
        _geo        = geofenceService,
        super(const ReminderInitial()) {
    on<LoadReminders>(_onLoad);
    on<AddReminderEvent>(_onAdd);
    on<UpdateReminderEvent>(_onUpdate);
    on<DeleteReminderEvent>(_onDelete);
    on<ToggleReminderEvent>(_onToggle);
    on<FilterRemindersEvent>(_onFilter);
  }

  final GetAllReminders _getAll;
  final AddReminder     _add;
  final UpdateReminder  _update;
  final DeleteReminder  _delete;
  final ToggleReminder  _toggle;
  final geo.AppGeofenceService _geo;


  // ── Handlers ─────────────────────────────────────────────────────────────

  Future<void> _onLoad(LoadReminders event, Emitter<ReminderState> emit) async {
    emit(const ReminderLoading());
    try {
      final reminders = await _getAll();
      emit(ReminderLoaded(reminders: reminders, activeFilter: AppConstants.filterAll));
      // Sync geofences with all active reminders on startup
      await _geo.registerAll(reminders.where((r) => r.isActive).toList());
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onAdd(AddReminderEvent event, Emitter<ReminderState> emit) async {
    final current = _currentLoaded();
    if (current == null) return;
    try {
      await _add(event.reminder);
      if (event.reminder.isActive) {
        await _geo.registerSingle(event.reminder);
      }
      final updated = await _getAll();
      emit(ReminderLoaded(reminders: updated, activeFilter: current.activeFilter));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onUpdate(UpdateReminderEvent event, Emitter<ReminderState> emit) async {
    final current = _currentLoaded();
    if (current == null) return;
    try {
      await _update(event.reminder);
      // Re-register geofence with potentially new coordinates / radius.
      await _geo.unregisterSingle(event.reminder.id);
      if (event.reminder.isActive) {
        await _geo.registerSingle(event.reminder);
      }
      final updated = await _getAll();
      emit(ReminderLoaded(reminders: updated, activeFilter: current.activeFilter));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteReminderEvent event, Emitter<ReminderState> emit) async {
    final current = _currentLoaded();
    if (current == null) return;
    try {
      await _delete(event.id);
      await _geo.unregisterSingle(event.id);
      final updated = await _getAll();
      emit(ReminderLoaded(reminders: updated, activeFilter: current.activeFilter));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onToggle(ToggleReminderEvent event, Emitter<ReminderState> emit) async {
    final current = _currentLoaded();
    if (current == null) return;
    try {
      await _toggle(event.id);
      // Sync geofence after toggle
      final updated = await _getAll();
      final toggled = updated.firstWhere((r) => r.id == event.id);
      if (toggled.isActive) {
        await _geo.registerSingle(toggled);
      } else {
        await _geo.unregisterSingle(event.id);
      }
      emit(ReminderLoaded(reminders: updated, activeFilter: current.activeFilter));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  void _onFilter(FilterRemindersEvent event, Emitter<ReminderState> emit) {
    final current = _currentLoaded();
    if (current == null) return;
    emit(ReminderLoaded(reminders: current.reminders, activeFilter: event.filter));
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Returns the current [ReminderLoaded] state, or [null] if not loaded yet.
  ReminderLoaded? _currentLoaded() {
    final s = state;
    return s is ReminderLoaded ? s : null;
  }
}
