import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'health_theme.dart';

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    final text = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: HealthColors.ink,
      displayColor: HealthColors.ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: HealthColors.track,
        onPrimary: Colors.white,
        secondary: HealthColors.ember,
        onSecondary: Colors.white,
        error: const Color(0xFFB3261E),
        onError: Colors.white,
        surface: HealthColors.panel,
        onSurface: HealthColors.ink,
        surfaceVariant: HealthColors.faint,
        onSurfaceVariant: HealthColors.muted,
        outline: HealthColors.line,
      ),
      scaffoldBackgroundColor: HealthColors.paper,
      textTheme: text,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: HealthColors.paper,
        foregroundColor: HealthColors.ink,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: HealthColors.ink,
          letterSpacing: -0.4,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: HealthColors.faint,
        selectedColor: HealthColors.track,
        labelStyle: const TextStyle(
          color: HealthColors.ink,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: HealthColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      cardTheme: CardThemeData(
        color: HealthColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: HealthColors.line),
        ),
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HealthColors.track,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HealthColors.track,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HealthColors.track,
          side: const BorderSide(color: HealthColors.track, width: 1.4),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: HealthColors.ink,
        contentTextStyle: const TextStyle(
          color: HealthColors.panel,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: HealthColors.ember,
        circularTrackColor: HealthColors.faint,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.58),
        labelStyle: const TextStyle(
          color: HealthColors.muted,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: const TextStyle(color: HealthColors.muted),
        prefixIconColor: HealthColors.track,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HealthColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HealthColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HealthColors.track, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData get dark => light;
}
