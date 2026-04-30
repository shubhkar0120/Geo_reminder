// ─────────────────────────────────────────────────────────────────────────────
// map_picker_screen.dart
// Full-screen OpenStreetMap (flutter_map) location picker.
//
// Features:
//  • OpenStreetMap tiles — completely free, no API key needed
//  • Nominatim search bar (OSM's free geocoding API)
//  • Tap-to-pin with draggable marker
//  • Live radius circle overlay
//  • "Use My Location" button
//  • Confirm button that returns {latLng, name} to the caller
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:convert';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/custom_button.dart';
import '../../blocs/map/map_bloc.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  // ── Controllers ───────────────────────────────────────────────────────────
  final MapController       _mapController  = MapController();
  final TextEditingController _searchCtrl   = TextEditingController();
  final FocusNode            _searchFocus   = FocusNode();

  // ── Search state ──────────────────────────────────────────────────────────
  List<_NominatimResult> _suggestions = [];
  bool  _searchLoading = false;
  Timer? _debounce;

  // ── Location name picked via reverse geocode / search ─────────────────────
  String _locationName = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Nominatim forward search ──────────────────────────────────────────────

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().length < 3) {
      setState(() => _suggestions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 600), () => _search(query));
  }

  Future<void> _search(String query) async {
    setState(() => _searchLoading = true);
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': query,
        'format': 'json',
        'limit': '6',
        'addressdetails': '1',
      });
      final res = await http.get(uri, headers: {
        // Nominatim requires a valid User-Agent.
        'User-Agent': 'GeoRemindApp/1.0 (academic project)',
      });
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        setState(() {
          _suggestions = data
              .map((e) => _NominatimResult.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {
      // Ignore network errors — user can still tap manually.
    } finally {
      if (mounted) setState(() => _searchLoading = false);
    }
  }

  // ── Nominatim reverse geocode ─────────────────────────────────────────────

  Future<void> _reverseGeocode(LatLng pos) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'lat': '${pos.latitude}',
        'lon': '${pos.longitude}',
        'format': 'json',
      });
      final res = await http.get(uri, headers: {
        'User-Agent': 'GeoRemindApp/1.0 (academic project)',
      });
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() => _locationName = data['display_name'] as String? ?? '');
      }
    } catch (_) {
      // Silently ignore — coordinates are still usable.
    }
  }

  // ── Map tap ───────────────────────────────────────────────────────────────

  void _onMapTap(TapPosition _, LatLng position) {
    context.read<MapBloc>().add(SelectLocation(position));
    _reverseGeocode(position);
    setState(() => _suggestions = []);
    _searchFocus.unfocus();
  }

  // ── Select from search results ────────────────────────────────────────────

  void _selectResult(_NominatimResult result) {
    final pos = LatLng(result.lat, result.lon);
    context.read<MapBloc>().add(SelectLocation(pos));
    _mapController.move(pos, 15);
    setState(() {
      _locationName = result.displayName;
      _searchCtrl.text = result.shortName;
      _suggestions   = [];
    });
    _searchFocus.unfocus();
  }

  // ── Use my location ───────────────────────────────────────────────────────

  void _useMyLocation() {
    context.read<MapBloc>().add(const CenterOnUser());
  }

  // ── Confirm selection ─────────────────────────────────────────────────────

  void _confirm(LatLng position) {
    context.pop({'latLng': position, 'name': _locationName});
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: BlocConsumer<MapBloc, MapState>(
        listener: (context, state) {
          // When CenterOnUser fires, move the camera to the new position.
          if (state is MapPickerReady) {
            _mapController.move(state.selectedPosition, 15);
          }
        },
        builder: (context, state) {
          final selected = state is MapPickerReady ? state.selectedPosition : null;
          final radius   = state is MapPickerReady ? state.radius : AppConstants.defaultRadius;

          return Stack(
            children: [
              // ── OpenStreetMap (flutter_map) ────────────────────────────
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(
                    AppConstants.defaultLatitude,
                    AppConstants.defaultLongitude,
                  ),
                  initialZoom: AppConstants.defaultZoom,
                  onTap: _onMapTap,
                ),
                children: [
                  // OSM tile layer — free, no key needed.
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.loc_app',
                  ),

                  // Geofence radius circle
                  if (selected != null)
                    CircleLayer(circles: [
                      CircleMarker(
                        point: selected,
                        radius: radius,
                        useRadiusInMeter: true,
                        color: AppColors.geofenceFill,
                        borderColor: AppColors.geofenceStroke,
                        borderStrokeWidth: 2,
                      ),
                    ]),

                  // Dropped pin
                  if (selected != null)
                    MarkerLayer(markers: [
                      Marker(
                        point: selected,
                        width: 48,
                        height: 48,
                        child: GestureDetector(
                          onTap: () => _confirm(selected),
                          child: const Icon(
                            Icons.location_pin,
                            color: AppColors.seedColor,
                            size: 48,
                          ),
                        ),
                      ),
                    ]),

                  // Attribution (required by OSM tile usage policy)
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),

              // ── Search bar ─────────────────────────────────────────────
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    children: [
                      // Back + Search field row
                      Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        color: scheme.surface,
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded),
                              onPressed: context.pop,
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                focusNode: _searchFocus,
                                onChanged: _onSearchChanged,
                                decoration: InputDecoration(
                                  hintText: AppStrings.searchPlace,
                                  border: InputBorder.none,
                                  suffixIcon: _searchLoading
                                      ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        )
                                      : _searchCtrl.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                  Icons.close_rounded),
                                              onPressed: () {
                                                _searchCtrl.clear();
                                                setState(
                                                    () => _suggestions = []);
                                              },
                                            )
                                          : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Search suggestions dropdown
                      if (_suggestions.isNotEmpty)
                        FadeIn(
                          child: Container(
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(30),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: _suggestions.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final r = _suggestions[i];
                                return ListTile(
                                  leading: const Icon(
                                      Icons.location_on_outlined),
                                  title: Text(
                                    r.shortName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    r.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onTap: () => _selectResult(r),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ── Bottom controls ────────────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Location name / coordinates chip
                        if (selected != null)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _locationName.isNotEmpty
                                  ? _locationName
                                  : 'Lat: ${selected.latitude.toStringAsFixed(5)}, '
                                      'Lng: ${selected.longitude.toStringAsFixed(5)}',
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                        Row(
                          children: [
                            // Use my location button
                            FloatingActionButton.small(
                              heroTag: 'myLocPicker',
                              onPressed: _useMyLocation,
                              tooltip: 'Use my location',
                              child: const Icon(Icons.my_location_rounded),
                            ),
                            const SizedBox(width: 12),
                            // Confirm button
                            Expanded(
                              child: CustomButton(
                                label: AppStrings.confirmLocation,
                                icon: Icons.check_rounded,
                                onPressed: selected != null
                                    ? () => _confirm(selected)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Nominatim result model ────────────────────────────────────────────────────

class _NominatimResult {
  const _NominatimResult({
    required this.lat,
    required this.lon,
    required this.displayName,
    required this.shortName,
  });

  final double lat;
  final double lon;
  final String displayName;
  final String shortName;

  factory _NominatimResult.fromJson(Map<String, dynamic> json) {
    final addr = json['address'] as Map<String, dynamic>? ?? {};
    final short = [
      addr['road'],
      addr['suburb'],
      addr['city'] ?? addr['town'] ?? addr['village'],
      addr['state'],
    ].where((s) => s != null && (s as String).isNotEmpty).take(2).join(', ');

    return _NominatimResult(
      lat:         double.parse(json['lat'] as String),
      lon:         double.parse(json['lon'] as String),
      displayName: json['display_name'] as String,
      shortName:   short.isEmpty ? (json['display_name'] as String) : short,
    );
  }
}
