// ─────────────────────────────────────────────────────────────────────────────
// notification_service.dart
// Wraps flutter_local_notifications for GeoRemind.
// Sets up the Android notification channel, shows geo-trigger notifications,
// and routes notification taps to the correct detail screen.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/notification_utils.dart';

/// Singleton service managing all local notifications.
class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();

  /// Access the shared instance.
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Callback invoked when a notification is tapped (app in background/killed).
  void Function(String? payload)? onNotificationTap;

  // ── Initialise ────────────────────────────────────────────────────────────

  /// Must be called before [showNotification] – typically from [main.dart].
  Future<void> init() async {
    // Android channel
    const androidChannel = AndroidNotificationChannel(
      AppStrings.notifChannelId,
      AppStrings.notifChannelName,
      description: 'Notifications when you enter or leave a saved location.',
      importance: Importance.max,
      playSound: true,
    );

    // Create the channel on Android
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // iOS / Android init settings
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onTap,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundTap,
    );

    debugPrint('[NotificationService] initialised');
  }

  // ── Show ──────────────────────────────────────────────────────────────────

  /// Displays a geofence-trigger notification for [reminderId].
  ///
  /// [entered] – true = entered the zone, false = exited.
  Future<void> showNotification({
    required String reminderId,
    required String title,
    required String locationName,
    bool entered = true,
  }) async {
    final body = entered
        ? '${AppStrings.notifEntered} $locationName.'
        : '${AppStrings.notifExited} $locationName.';

    final androidDetails = AndroidNotificationDetails(
      AppStrings.notifChannelId,
      AppStrings.notifChannelName,
      channelDescription: 'Location reminder alerts',
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(body),
      // Dismiss action
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'dismiss',
          AppStrings.notifDismiss,
          cancelNotification: true,
        ),
      ],
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.show(
      reminderId.hashCode,            // unique per reminder
      title,
      body,
      details,
      payload: NotificationUtils.buildPayload(reminderId),
    );
  }

  // ── Cancel ────────────────────────────────────────────────────────────────

  /// Cancels the notification for a specific reminder.
  Future<void> cancelNotification(String reminderId) async {
    await _plugin.cancel(reminderId.hashCode);
  }

  /// Cancels all pending notifications.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ── Tap Handlers ──────────────────────────────────────────────────────────

  void _onTap(NotificationResponse response) {
    onNotificationTap?.call(response.payload);
  }
}

/// Top-level background tap handler (must be top-level for isolate support).
@pragma('vm:entry-point')
void _onBackgroundTap(NotificationResponse response) {
  // Background taps are handled when the app resumes via
  // FlutterLocalNotificationsPlugin.getNotificationAppLaunchDetails().
  debugPrint('[Notif] background tap: ${response.payload}');
}
