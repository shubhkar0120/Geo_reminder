// ─────────────────────────────────────────────────────────────────────────────
// home_screen.dart
// Main shell with bottom navigation: Reminders / Map / Settings.
// Loads reminders when first shown.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../blocs/reminder/reminder_bloc.dart';
import '../map_overview/map_overview_screen.dart';
import '../settings/settings_screen.dart';
import 'reminder_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _screens = const [
    ReminderListScreen(),
    MapOverviewScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load reminders when home first appears.
    context.read<ReminderBloc>().add(const LoadReminders());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          // Permission / settings shortcut
          if (_currentIndex == 0)
            IconButton(
              icon: const Icon(Icons.manage_search_rounded),
              tooltip: 'Filter',
              onPressed: () {},
            ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      // ── FAB (Reminders tab only) ─────────────────────────────────────────
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/home/add'),
              icon: const Icon(Icons.add_location_alt_rounded),
              label: const Text('Add Reminder'),
            )
          : null,

      // ── Bottom Navigation ────────────────────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_rounded),
            activeIcon: Icon(Icons.list_alt),
            label: 'Reminders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map_rounded),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  static const _titles = [
    AppStrings.reminders,
    AppStrings.mapOverview,
    AppStrings.settings,
  ];
}
