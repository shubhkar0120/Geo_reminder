// ─────────────────────────────────────────────────────────────────────────────
// reminder_card.dart
// Swipe-to-delete reminder list item with status badge and toggle switch.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../domain/entities/reminder.dart';
import '../../../blocs/reminder/reminder_bloc.dart';

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.index,
  });

  final Reminder reminder;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return FadeInUp(
      delay: Duration(milliseconds: index * 60),
      duration: const Duration(milliseconds: 400),
      child: Dismissible(
        key: ValueKey(reminder.id),
        direction: DismissDirection.endToStart,
        background: _swipeBackground(scheme),
        confirmDismiss: (_) => _confirmDelete(context),
        onDismissed: (_) => _onDelete(context),
        child: GestureDetector(
          onTap: () => context.push('/home/detail/${reminder.id}'),
          child: Hero(
            tag: 'reminder-${reminder.id}',
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // ── Status icon ──────────────────────────────────────
                    _StatusDot(reminder: reminder),
                    const SizedBox(width: 14),

                    // ── Content ──────────────────────────────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reminder.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 13),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  reminder.locationName.isEmpty
                                      ? LocationUtils.formatCoordinates(
                                          reminder.latitude, reminder.longitude)
                                      : reminder.locationName,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.radar_rounded, size: 13),
                              const SizedBox(width: 3),
                              Text(
                                LocationUtils.formatRadius(reminder.radius),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(Icons.schedule_rounded, size: 13),
                              const SizedBox(width: 3),
                              Text(
                                AppDateUtils.relativeDate(reminder.createdAt),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── Toggle ───────────────────────────────────────────
                    Switch(
                      value: reminder.isActive,
                      onChanged: (_) {
                        context.read<ReminderBloc>().add(
                              ToggleReminderEvent(reminder.id),
                            );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Swipe background ──────────────────────────────────────────────────────

  Widget _swipeBackground(ColorScheme scheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.error,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
    );
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Reminder?'),
        content: Text('Are you sure you want to delete "${reminder.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _onDelete(BuildContext context) {
    context.read<ReminderBloc>().add(DeleteReminderEvent(reminder.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Reminder deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            // Re-add the reminder (simple undo via add use-case)
            context.read<ReminderBloc>().add(AddReminderEvent(reminder));
          },
        ),
      ),
    );
  }
}

/// Colour-coded dot indicating the reminder's current status.
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.reminder});
  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;

    if (reminder.isTriggered) {
      color = AppColors.triggered;
      label = 'Triggered';
    } else if (reminder.isActive) {
      color = AppColors.active;
      label = 'Active';
    } else {
      color = AppColors.disabled;
      label = 'Disabled';
    }

    return Column(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(120),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
