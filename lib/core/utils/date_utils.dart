// ─────────────────────────────────────────────────────────────────────────────
// date_utils.dart
// Date/time formatting helpers.
// Note: Named AppDateUtils to avoid collision with Flutter's built-in DateUtils.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:intl/intl.dart';

/// Date & time helpers used across the application.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFormat     = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _timeFormat     = DateFormat('hh:mm a');

  /// Formats a [DateTime] as "29 Apr 2026".
  static String formatDate(DateTime dt) => _dateFormat.format(dt);

  /// Formats a [DateTime] as "29 Apr 2026, 10:30 AM".
  static String formatDateTime(DateTime dt) => _dateTimeFormat.format(dt);

  /// Formats a [DateTime] as "10:30 AM".
  static String formatTime(DateTime dt) => _timeFormat.format(dt);

  /// Returns a human-readable relative label:
  ///  "Today", "Yesterday", or the formatted date.
  static String relativeDate(DateTime dt) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day   = DateTime(dt.year, dt.month, dt.day);
    final diff  = today.difference(day).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return formatDate(dt);
  }
}
