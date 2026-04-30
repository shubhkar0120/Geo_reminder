// ─────────────────────────────────────────────────────────────────────────────
// permission_utils.dart
// Wrappers around permission_handler for location permissions.
// Centralises all permission checks so screens never import
// permission_handler directly.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// Utility class for requesting and checking runtime permissions.
class PermissionUtils {
  PermissionUtils._();

  /// Returns [true] if precise location permission is granted.
  static Future<bool> hasLocationPermission() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  /// Returns [true] if background location permission is granted (Android only).
  static Future<bool> hasBackgroundLocationPermission() async {
    if (!Platform.isAndroid) return true; // iOS handles this via Info.plist
    final status = await Permission.locationAlways.status;
    return status.isGranted;
  }

  /// Requests foreground location permission.
  /// Returns [true] if granted.
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  /// Requests background location permission.
  /// On Android 10+, must be requested AFTER foreground permission is granted.
  /// Returns [true] if granted.
  static Future<bool> requestBackgroundLocationPermission() async {
    if (!Platform.isAndroid) return true;
    final status = await Permission.locationAlways.request();
    return status.isGranted;
  }

  /// Requests notification permission (Android 13+ / iOS).
  /// Returns [true] if granted.
  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Opens the app's settings page (for permanently denied permissions).
  static Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Returns [true] if ALL required permissions are granted.
  static Future<bool> areAllPermissionsGranted() async {
    final foreground  = await hasLocationPermission();
    final background  = await hasBackgroundLocationPermission();
    return foreground && background;
  }

  /// Logs the current status of all relevant permissions.
  /// Only active in debug builds.
  static Future<void> logPermissionStatus() async {
    if (!kDebugMode) return;
    debugPrint('[Permissions] locationWhenInUse = ${await Permission.locationWhenInUse.status}');
    debugPrint('[Permissions] locationAlways    = ${await Permission.locationAlways.status}');
    debugPrint('[Permissions] notification      = ${await Permission.notification.status}');
  }
}
