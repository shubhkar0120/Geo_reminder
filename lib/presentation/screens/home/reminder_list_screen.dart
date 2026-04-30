// ─────────────────────────────────────────────────────────────────────────────
// reminder_list_screen.dart
// The scrollable list of reminders with stats, filters, and empty state.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import 'widgets/filter_chips_row.dart';
import 'widgets/reminder_card.dart';
import 'widgets/stats_card.dart';

class ReminderListScreen extends StatelessWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReminderBloc, ReminderState>(
      builder: (context, state) {
        if (state is ReminderLoading || state is ReminderInitial) {
          return const ShimmerList();
        }

        if (state is ReminderError) {
          return EmptyStateWidget(
            title: 'Something went wrong',
            description: state.message,
            icon: Icons.error_outline_rounded,
          );
        }

        if (state is ReminderLoaded) {
          return Column(
            children: [
              // Stats Card
              StatsCard(
                total:     state.totalCount,
                active:    state.activeCount,
                triggered: state.triggeredCount,
              ),

              const SizedBox(height: 4),

              // Filter Chips
              FilterChipsRow(
                activeFilter: state.activeFilter,
                onFilterChanged: (filter) {
                  context
                      .read<ReminderBloc>()
                      .add(FilterRemindersEvent(filter));
                },
              ),

              const SizedBox(height: 8),

              // Reminder list
              Expanded(
                child: state.filtered.isEmpty
                    ? EmptyStateWidget(
                        title: AppStrings.noRemindersTitle,
                        description: AppStrings.noRemindersBody,
                        icon: Icons.location_off_outlined,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: state.filtered.length,
                        itemBuilder: (_, i) => ReminderCard(
                          reminder: state.filtered[i],
                          index: i,
                        ),
                      ),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
