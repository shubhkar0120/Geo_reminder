// ─────────────────────────────────────────────────────────────────────────────
// map_bloc.dart
// BLoC for map operations — uses latlong2 + OpenStreetMap (no API key).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';


import '../../../domain/usecases/get_all_reminders.dart';
import '../../../services/location_service.dart';

part 'map_event.dart';
part 'map_state.dart';

/// BLoC that handles:
///  - Loading all active reminder positions for the Overview tab.
///  - Tracking the selected position in the Map Picker screen.
///  - Fetching the device's current GPS position.
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc({
    required GetAllReminders getAllReminders,
    required LocationService locationService,
  })  : _getAll = getAllReminders,
        _location = locationService,
        super(const MapInitial()) {
    on<LoadMapMarkers>(_onLoad);
    on<SelectLocation>(_onSelect);
    on<UpdatePickerRadius>(_onUpdateRadius);
    on<CenterOnUser>(_onCenterUser);
  }

  final GetAllReminders _getAll;
  final LocationService _location;

  // ── Handlers ─────────────────────────────────────────────────────────────

  Future<void> _onLoad(LoadMapMarkers event, Emitter<MapState> emit) async {
    emit(const MapLoading());
    try {
      final reminders = await _getAll();
      LatLng? userPos;
      try {
        final pos = await _location.getCurrentPosition();
        userPos = LatLng(pos.latitude, pos.longitude);
      } catch (_) {
        // GPS unavailable — overview still works without user pin.
      }
      emit(MapOverviewReady(reminders: reminders, userPosition: userPos));
    } catch (e) {
      emit(MapError(e.toString()));
    }
  }

  void _onSelect(SelectLocation event, Emitter<MapState> emit) {
    final currentRadius = state is MapPickerReady
        ? (state as MapPickerReady).radius
        : 200.0;
    emit(MapPickerReady(
      selectedPosition: event.position,
      radius: currentRadius,
    ));
  }

  void _onUpdateRadius(UpdatePickerRadius event, Emitter<MapState> emit) {
    if (state is MapPickerReady) {
      emit(MapPickerReady(
        selectedPosition: (state as MapPickerReady).selectedPosition,
        radius: event.radius,
      ));
    }
  }

  Future<void> _onCenterUser(CenterOnUser event, Emitter<MapState> emit) async {
    try {
      final pos = await _location.getCurrentPosition();
      final userLatLng = LatLng(pos.latitude, pos.longitude);
      // Emit SelectLocation so the picker can move camera + place marker.
      add(SelectLocation(userLatLng));
    } catch (_) {
      // Silently ignore — user can still pick manually.
    }
  }
}
