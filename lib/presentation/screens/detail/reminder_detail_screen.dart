// ─────────────────────────────────────────────────────────────────────────────
// reminder_detail_screen.dart
// Full-detail view for a single reminder.
// Mini-map uses flutter_map + OSM tiles (free, no API key).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/location_utils.dart';
import '../../../domain/entities/reminder.dart';
import '../../blocs/reminder/reminder_bloc.dart';

class ReminderDetailScreen extends StatelessWidget {
  const ReminderDetailScreen({super.key, required this.reminderId});

  final String reminderId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReminderBloc, ReminderState>(
      builder: (context, state) {
        if (state is! ReminderLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final reminder = state.reminders
            .cast<Reminder?>()
            .firstWhere((r) => r?.id == reminderId, orElse: () => null);

        if (reminder == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Reminder')),
            body: const Center(child: Text('Reminder not found')),
          );
        }

        return _DetailView(reminder: reminder);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.reminder});
  final Reminder reminder;

  Color get _statusColor {
    if (reminder.isTriggered) return AppColors.triggered;
    if (reminder.isActive)    return AppColors.active;
    return AppColors.disabled;
  }

  String get _statusLabel {
    if (reminder.isTriggered) return 'Triggered';
    if (reminder.isActive)    return 'Active';
    return 'Disabled';
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;
    final center = LatLng(reminder.latitude, reminder.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder Detail'),
        actions: [
          // Edit
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: AppStrings.edit,
            onPressed: () => context.push('/home/add?id=${reminder.id}'),
          ),
          // Delete
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            tooltip: AppStrings.delete,
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero title card ───────────────────────────────────────
            Hero(
              tag: 'reminder-${reminder.id}',
              child: FadeInDown(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                reminder.title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _StatusBadge(
                              label: _statusLabel,
                              color: _statusColor,
                            ),
                          ],
                        ),
                        if (reminder.description.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            reminder.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Info rows ─────────────────────────────────────────────
            _InfoCard(children: [
              _InfoRow(
                icon: Icons.location_on_rounded,
                label: 'Location',
                value: reminder.locationName.isEmpty
                    ? LocationUtils.formatCoordinates(
                        reminder.latitude, reminder.longitude)
                    : reminder.locationName,
              ),
              _InfoRow(
                icon: Icons.radar_rounded,
                label: 'Radius',
                value: LocationUtils.formatRadius(reminder.radius),
              ),
              _InfoRow(
                icon: Icons.repeat_rounded,
                label: 'Repeat',
                value: reminder.repeatType.toUpperCase(),
              ),
              _InfoRow(
                icon: Icons.calendar_today_rounded,
                label: 'Created',
                value: AppDateUtils.formatDateTime(reminder.createdAt),
              ),
            ]),

            const SizedBox(height: 16),

            // ── Mini OSM map preview ──────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 220,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 15,
                    // Disable interactions in the preview.
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.loc_app',
                    ),
                    CircleLayer(circles: [
                      CircleMarker(
                        point: center,
                        radius: reminder.radius,
                        useRadiusInMeter: true,
                        color: AppColors.geofenceFill,
                        borderColor: AppColors.geofenceStroke,
                        borderStrokeWidth: 2,
                      ),
                    ]),
                    MarkerLayer(markers: [
                      Marker(
                        point: center,
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.location_pin,
                          color: _statusColor,
                          size: 40,
                        ),
                      ),
                    ]),
                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Toggle ────────────────────────────────────────────────
            SwitchListTile(
              value: reminder.isActive,
              onChanged: (_) => context
                  .read<ReminderBloc>()
                  .add(ToggleReminderEvent(reminder.id)),
              title: const Text('Enable Reminder'),
              subtitle: Text(
                reminder.isActive
                    ? 'Geofence monitoring is active'
                    : 'Geofence monitoring is paused',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: Text('Delete "${reminder.title}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ReminderBloc>().add(DeleteReminderEvent(reminder.id));
      context.pop();
    }
  }
}

// ── Reusable sub-widgets ──────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});
  final String label;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: children),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String   label;
  final String   value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
