// ─────────────────────────────────────────────────────────────────────────────
// map_state.dart
// States for MapBloc — uses latlong2.LatLng (no API key required).
// ─────────────────────────────────────────────────────────────────────────────

part of 'map_bloc.dart';

abstract class MapState extends Equatable {
  const MapState();
  @override
  List<Object?> get props => [];
}

/// Initial / idle state.
class MapInitial extends MapState {
  const MapInitial();
}

/// Loading markers or user location.
class MapLoading extends MapState {
  const MapLoading();
}

/// Error state.
class MapError extends MapState {
  const MapError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

/// Picker mode — a single location has been selected.
class MapPickerReady extends MapState {
  const MapPickerReady({
    required this.selectedPosition,
    this.radius = 200,
  });

  final LatLng selectedPosition;
  final double radius;

  @override
  List<Object?> get props => [selectedPosition, radius];
}

/// Overview mode — all reminders displayed as markers.
///
/// The screen builds its own [Marker] / [CircleMarker] layers from [reminders].
class MapOverviewReady extends MapState {
  const MapOverviewReady({required this.reminders, this.userPosition});

  final List<dynamic> reminders; // List<Reminder> kept as dynamic to avoid circular import
  final LatLng? userPosition;

  @override
  List<Object?> get props => [reminders, userPosition];
}
