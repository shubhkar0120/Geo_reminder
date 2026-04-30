// ─────────────────────────────────────────────────────────────────────────────
// map_event.dart
// Events for MapBloc — uses latlong2.LatLng (no API key required).
// ─────────────────────────────────────────────────────────────────────────────

part of 'map_bloc.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();
  @override
  List<Object?> get props => [];
}

/// Load all active reminders as map markers (overview mode).
class LoadMapMarkers extends MapEvent {
  const LoadMapMarkers();
}

/// User tapped / selected a position on the map (picker mode).
class SelectLocation extends MapEvent {
  const SelectLocation(this.position);
  final LatLng position;
  @override
  List<Object?> get props => [position];
}

/// Update the displayed radius circle in picker mode.
class UpdatePickerRadius extends MapEvent {
  const UpdatePickerRadius(this.radius);
  final double radius;
  @override
  List<Object?> get props => [radius];
}

/// Move the map camera to the user's current GPS position.
class CenterOnUser extends MapEvent {
  const CenterOnUser();
}
