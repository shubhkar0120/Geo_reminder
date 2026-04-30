// ─────────────────────────────────────────────────────────────────────────────
// notification_utils.dart
// Static helpers for building notification payloads and launching detail
// screens from notification taps.  The heavy lifting (channel setup,
// show()) lives in NotificationService.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Utility functions related to notification payloads and tap routing.
class NotificationUtils {
  NotificationUtils._();

  /// Builds a notification payload string containing the reminder id.
  /// Format: "reminderId:<id>"
  static String buildPayload(String reminderId) => 'reminderId:$reminderId';

  /// Parses a reminder id from a notification payload.
  /// Returns [null] if the payload is invalid.
  static String? parseReminderId(String? payload) {
    if (payload == null || !payload.startsWith('reminderId:')) return null;
    return payload.replaceFirst('reminderId:', '');
  }

  /// Navigates to the reminder detail screen when a notification is tapped.
  /// [navigatorKey] must be attached to the root navigator.
  static void handleNotificationTap({
    required String? payload,
    required GlobalKey<NavigatorState> navigatorKey,
  }) {
    final id = parseReminderId(payload);
    if (id == null) return;

    final context = navigatorKey.currentContext;
    if (context == null) return;

    // Navigate to detail page – GoRouter context extension method.
    context.push('/home/detail/$id');
  }
}
