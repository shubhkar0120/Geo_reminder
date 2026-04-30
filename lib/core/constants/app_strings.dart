// ─────────────────────────────────────────────────────────────────────────────
// app_strings.dart
// All user-facing strings in one place for easy localisation later.
// ─────────────────────────────────────────────────────────────────────────────

/// Static string constants used across the GeoRemind UI.
class AppStrings {
  AppStrings._();

  // ── App ───────────────────────────────────────────────────────────────────
  static const String appName        = 'GeoRemind';
  static const String appTagline     = 'Smart Reminders, Wherever You Go';

  // ── Onboarding ────────────────────────────────────────────────────────────
  static const List<String> onboardingTitles = [
    'Set Location Reminders',
    'Never Miss a Beat',
    'Total Control',
  ];
  static const List<String> onboardingDescriptions = [
    'Pin reminders to any place on the map. GeoRemind will alert you the moment you arrive.',
    'Background monitoring works even when the app is closed, so you never miss an important task.',
    'Customise radius, repeat schedule, and notification preferences for every reminder.',
  ];

  // ── Home ──────────────────────────────────────────────────────────────────
  static const String reminders         = 'Reminders';
  static const String noRemindersTitle  = 'No Reminders Yet';
  static const String noRemindersBody   = 'Tap the + button to add your first location-based reminder.';
  static const String filterAll         = 'All';
  static const String filterActive      = 'Active';
  static const String filterTriggered   = 'Triggered';
  static const String statsTotal        = 'Total';
  static const String statsActive       = 'Active';
  static const String statsTriggered    = 'Triggered';

  // ── Add / Edit Reminder ───────────────────────────────────────────────────
  static const String addReminder       = 'Add Reminder';
  static const String editReminder      = 'Edit Reminder';
  static const String titleLabel        = 'Title';
  static const String titleHint         = 'e.g. Buy groceries';
  static const String descriptionLabel  = 'Description';
  static const String descriptionHint   = 'Optional notes…';
  static const String locationLabel     = 'Location';
  static const String pickOnMap         = 'Pick on Map';
  static const String radiusLabel       = 'Radius';
  static const String repeatLabel       = 'Repeat';
  static const String save              = 'Save';
  static const String cancel            = 'Cancel';
  static const String delete            = 'Delete';
  static const String edit              = 'Edit';

  // ── Repeat Options ────────────────────────────────────────────────────────
  static const String repeatOnce    = 'Once';
  static const String repeatDaily   = 'Daily';
  static const String repeatWeekly  = 'Weekly';

  // ── Map ───────────────────────────────────────────────────────────────────
  static const String mapOverview    = 'Map Overview';
  static const String searchPlace    = 'Search a place…';
  static const String useMyLocation  = 'Use My Location';
  static const String confirmLocation = 'Confirm Location';

  // ── Settings ──────────────────────────────────────────────────────────────
  static const String settings           = 'Settings';
  static const String darkMode           = 'Dark Mode';
  static const String defaultRadius      = 'Default Radius';
  static const String notificationSound  = 'Notification Sound';
  static const String about              = 'About GeoRemind';
  static const String version            = 'Version 1.0.0';

  // ── Permissions ───────────────────────────────────────────────────────────
  static const String permissionTitle   = 'Location Access Required';
  static const String permissionBody    = 'GeoRemind needs precise location access — including background — to monitor your saved places and send timely reminders.';
  static const String allowLocation     = 'Allow Location Access';
  static const String permissionDenied  = 'Location permission is required to use GeoRemind.';

  // ── Notifications ─────────────────────────────────────────────────────────
  static const String notifChannelId   = 'geo_reminder_channel';
  static const String notifChannelName = 'Location Reminders';
  static const String notifEntered     = 'You have arrived at';
  static const String notifExited      = 'You have left';
  static const String notifDismiss     = 'Dismiss';

  // ── Snack bars ────────────────────────────────────────────────────────────
  static const String reminderDeleted = 'Reminder deleted';
  static const String undo            = 'UNDO';
  static const String reminderSaved   = 'Reminder saved successfully';
  static const String reminderUpdated = 'Reminder updated';
  static const String errorOccurred   = 'An error occurred. Please try again.';

  // ── Validation ────────────────────────────────────────────────────────────
  static const String fieldRequired      = 'This field is required';
  static const String locationRequired   = 'Please pick a location on the map';
}
