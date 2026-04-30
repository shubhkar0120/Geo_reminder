// ─────────────────────────────────────────────────────────────────────────────
// app_constants.dart
// Non-string, non-color app-wide constants (durations, keys, defaults…).
// ─────────────────────────────────────────────────────────────────────────────

/// Miscellaneous constants shared across the application.
class AppConstants {
  AppConstants._();

  // ── Hive ──────────────────────────────────────────────────────────────────
  static const String reminderBoxName = 'reminders';

  // ── SharedPreferences Keys ────────────────────────────────────────────────
  static const String keyOnboardingDone  = 'onboarding_done';
  static const String keyThemeMode       = 'theme_mode';      // 'light' | 'dark'
  static const String keyDefaultRadius   = 'default_radius';  // double (meters)
  static const String keyNotifSound      = 'notif_sound';     // bool

  // ── Geofence Defaults ────────────────────────────────────────────────────
  static const double defaultRadius    = 200.0;  // meters
  static const double minRadius        = 50.0;
  static const double maxRadius        = 5000.0;
  static const int    radiusDivisions  = 99;     // slider steps

  // ── Maps ──────────────────────────────────────────────────────────────────
  static const double defaultLatitude  = 28.6139; // New Delhi (fallback)
  static const double defaultLongitude = 77.2090;
  static const double defaultZoom      = 15.0;

  // ── Animation Durations ───────────────────────────────────────────────────
  static const Duration splashDuration      = Duration(seconds: 3);
  static const Duration shortAnimation      = Duration(milliseconds: 300);
  static const Duration mediumAnimation     = Duration(milliseconds: 600);

  // ── Notification ─────────────────────────────────────────────────────────
  static const int notifId = 1001; // base ID; reminder-specific IDs use hashCode

  // ── Repeat Types ─────────────────────────────────────────────────────────
  static const String repeatOnce   = 'once';
  static const String repeatDaily  = 'daily';
  static const String repeatWeekly = 'weekly';

  // ── Filter Types ─────────────────────────────────────────────────────────
  static const String filterAll       = 'all';
  static const String filterActive    = 'active';
  static const String filterTriggered = 'triggered';
}
