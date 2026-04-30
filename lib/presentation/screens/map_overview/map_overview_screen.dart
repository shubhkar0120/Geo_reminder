// ─────────────────────────────────────────────────────────────────────────────
// map_overview_screen.dart
// Shows all active reminders as coloured pins on an OpenStreetMap.
// Uses flutter_map (free, no API key). Tapping a marker opens a quick
// BottomSheet preview with a link to the full detail screen.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../blocs/map/map_bloc.dart';

import '../../../domain/entities/reminder.dart';

class MapOverviewScreen extends StatefulWidget {
  const MapOverviewScreen({super.key});

  @override
  State<MapOverviewScreen> createState() => _MapOverviewScreenState();
}

class _MapOverviewScreenState extends State<MapOverviewScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const LoadMapMarkers());
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // ── Marker color by status ────────────────────────────────────────────────

  Color _markerColor(Reminder r) {
    if (r.isTriggered) return AppColors.triggered;
    if (r.isActive)    return AppColors.active;
    return AppColors.disabled;
  }

  // ── Tapping a marker ─────────────────────────────────────────────────────

  void _onMarkerTap(Reminder reminder) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status indicator
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _markerColor(reminder),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  reminder.isTriggered
                      ? 'Triggered'
                      : reminder.isActive
                          ? 'Active'
                          : 'Disabled',
                  style: TextStyle(
                    color: _markerColor(reminder),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              reminder.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            if (reminder.locationName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                reminder.locationName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                maxLines: 2,
              ),
            ],

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/home/detail/${reminder.id}');
                },
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapBloc, MapState>(
      builder: (context, state) {
        if (state is MapLoading || state is MapInitial) {
          return const LoadingWidget();
        }
        if (state is MapError) {
          return Center(child: Text(state.message));
        }

        // Extract reminders from state.
        final reminders = (state is MapOverviewReady)
            ? state.reminders.cast<Reminder>()
            : <Reminder>[];
        final userPos = state is MapOverviewReady ? state.userPosition : null;

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: userPos ??
                LatLng(
                  AppConstants.defaultLatitude,
                  AppConstants.defaultLongitude,
                ),
            initialZoom: 12,
          ),
          children: [
            // ── OSM Tile Layer (free, no key) ──────────────────────────
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.loc_app',
            ),

            // ── Geofence radius circles ────────────────────────────────
            CircleLayer(
              circles: reminders
                  .map(
                    (r) => CircleMarker(
                      point: LatLng(r.latitude, r.longitude),
                      radius: r.radius,
                      useRadiusInMeter: true,
                      color: _markerColor(r).withAlpha(40),
                      borderColor: _markerColor(r).withAlpha(180),
                      borderStrokeWidth: 2,
                    ),
                  )
                  .toList(),
            ),

            // ── Reminder pins ──────────────────────────────────────────
            MarkerLayer(
              markers: reminders
                  .map(
                    (r) => Marker(
                      point: LatLng(r.latitude, r.longitude),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => _onMarkerTap(r),
                        child: Icon(
                          Icons.location_pin,
                          color: _markerColor(r),
                          size: 40,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

            // ── User location pin ──────────────────────────────────────
            if (userPos != null)
              MarkerLayer(markers: [
                Marker(
                  point: userPos,
                  width: 20,
                  height: 20,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ]),

            // OSM attribution (required by tile usage policy)
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        );
      },
    );
  }
}
