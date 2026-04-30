// ─────────────────────────────────────────────────────────────────────────────
// app_theme.dart
// Light theme for GeoRemind using Material 3 (Material You).
// Uses Poppins via google_fonts and the brand seed colour #6200EE.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Returns the Material 3 light [ThemeData] for GeoRemind.
ThemeData buildLightTheme() {
  // Generate the full M3 colour scheme from the seed colour.
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.seedColor,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,

    // ── Typography ──────────────────────────────────────────────────────────
    textTheme: GoogleFonts.poppinsTextTheme().copyWith(
      displayLarge:  GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 57),
      displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 45),
      headlineLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 32),
      headlineMedium:GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 28),
      headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 24),
      titleLarge:    GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22),
      titleMedium:   GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 16),
      bodyLarge:     GoogleFonts.poppins(fontWeight: FontWeight.w400, fontSize: 16),
      bodyMedium:    GoogleFonts.poppins(fontWeight: FontWeight.w400, fontSize: 14),
      labelLarge:    GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
    ),

    // ── AppBar ──────────────────────────────────────────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 20,
        color: colorScheme.onPrimary,
      ),
    ),

    // ── Card ─────────────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.cardLight,
    ),

    // ── FloatingActionButton ─────────────────────────────────────────────────
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // ── ElevatedButton ───────────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),

    // ── Input Decoration ─────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    // ── SnackBar ─────────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: GoogleFonts.poppins(color: colorScheme.onInverseSurface),
    ),

    // ── BottomNavigationBar ──────────────────────────────────────────────────
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      backgroundColor: colorScheme.surface,
      elevation: 8,
      selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12),
      unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
    ),

    // ── Chip ─────────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      selectedColor: colorScheme.primaryContainer,
      labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
    ),
  );
}
