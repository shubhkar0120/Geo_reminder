// ─────────────────────────────────────────────────────────────────────────────
// app_router.dart
// GoRouter configuration for GeoRemind.
// All named routes live here. Screens are lazily imported to keep this
// file readable; change only route definitions here, not screen widgets.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/add_reminder/add_reminder_screen.dart';
import '../../presentation/screens/detail/reminder_detail_screen.dart';
import '../../presentation/screens/map_picker/map_picker_screen.dart';
import '../../presentation/screens/map_overview/map_overview_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/permission/permission_screen.dart';

/// Singleton router instance consumed by [MaterialApp.router].
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: false,
  routes: [
    // ── Splash ───────────────────────────────────────────────────────────────
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
    ),

    // ── Onboarding ───────────────────────────────────────────────────────────
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      pageBuilder: (context, state) => _fadePage(state, const OnboardingScreen()),
    ),

    // ── Main Shell (bottom nav) ───────────────────────────────────────────────
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) => _fadePage(state, const HomeScreen()),
      routes: [
        // Add / Edit Reminder
        GoRoute(
          path: 'add',
          name: 'add-reminder',
          pageBuilder: (context, state) {
            // Optional: pass existing reminder id for edit mode
            final reminderId = state.uri.queryParameters['id'];
            return _slidePage(state, AddReminderScreen(reminderId: reminderId));
          },
        ),
        // Reminder Detail
        GoRoute(
          path: 'detail/:id',
          name: 'reminder-detail',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return _slidePage(state, ReminderDetailScreen(reminderId: id));
          },
        ),
        // Map Picker (returns LatLng via GoRouter pop result)
        GoRoute(
          path: 'map-picker',
          name: 'map-picker',
          pageBuilder: (context, state) => _slidePage(state, const MapPickerScreen()),
        ),
        // Map Overview
        GoRoute(
          path: 'map-overview',
          name: 'map-overview',
          pageBuilder: (context, state) => _slidePage(state, const MapOverviewScreen()),
        ),
        // Settings
        GoRoute(
          path: 'settings',
          name: 'settings',
          pageBuilder: (context, state) => _slidePage(state, const SettingsScreen()),
        ),
        // Permission
        GoRoute(
          path: 'permissions',
          name: 'permissions',
          pageBuilder: (context, state) => _slidePage(state, const PermissionScreen()),
        ),
      ],
    ),
  ],

  // ── Error page ────────────────────────────────────────────────────────────
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Route not found: ${state.uri.path}'),
    ),
  ),
);

// ── Helper page builders ──────────────────────────────────────────────────────

/// Fade transition page.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// Slide-up transition page.
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, animation, __, child) {
      const begin = Offset(0.0, 0.05);
      const end   = Offset.zero;
      final tween = Tween(begin: begin, end: end)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}
