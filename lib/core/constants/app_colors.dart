// ─────────────────────────────────────────────────────────────────────────────
// app_colors.dart
// Centralized color constants for GeoRemind.
// All colors reference Material 3 roles to keep the palette consistent
// across light and dark themes.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// Static color constants used throughout the application.
/// Do NOT use raw hex values elsewhere – always reference this class.
class AppColors {
  AppColors._(); // prevent instantiation

  // ── Brand / Seed ──────────────────────────────────────────────────────────
  static const Color seedColor    = Color(0xFF6200EE); // Deep Purple
  static const Color secondary    = Color(0xFF03DAC5); // Teal
  static const Color tertiary     = Color(0xFFFF6F00); // Amber (for triggered)

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color active       = Color(0xFF2E7D32); // Green – active reminder
  static const Color triggered    = Color(0xFFF57C00); // Orange – triggered reminder
  static const Color disabled     = Color(0xFF9E9E9E); // Grey – disabled reminder
  static const Color error        = Color(0xFFB00020); // Error red

  // ── Surface / Background ─────────────────────────────────────────────────
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark  = Color(0xFF1E1E1E);
  static const Color cardLight    = Color(0xFFF5F5F5);
  static const Color cardDark     = Color(0xFF2C2C2C);

  // ── Geofence circle overlay ───────────────────────────────────────────────
  static const Color geofenceFill    = Color(0x306200EE); // 18% opacity purple
  static const Color geofenceStroke  = Color(0xFF6200EE);

  // ── Gradient stops ────────────────────────────────────────────────────────
  static const Color gradientStart = Color(0xFF6200EE);
  static const Color gradientEnd   = Color(0xFF9C27B0);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimaryLight   = Color(0xFF1C1B1F);
  static const Color textSecondaryLight = Color(0xFF49454F);
  static const Color textPrimaryDark    = Color(0xFFE6E1E5);
  static const Color textSecondaryDark  = Color(0xFFCAC4D0);
}
