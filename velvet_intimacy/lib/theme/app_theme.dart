import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VelvetColors {
  static const Color background = Color(0xFFFAF6F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF6EFEF);
  static const Color primary = Color(0xFF6E142C);
  static const Color primaryDark = Color(0xFF4D0D1E);
  static const Color primarySoft = Color(0xFFF3E4E8);
  static const Color goldAccent = Color(0xFFD99B43);
  static const Color border = Color(0xFFECE2E4);
  static const Color textPrimary = Color(0xFF22181C);
  static const Color textSecondary = Color(0xFF7B6C71);
  static const Color success = Color(0xFF2D7A5E);
  static const Color danger = Color(0xFFB4233E);
}

class VelvetTheme {
  static ThemeData build() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: VelvetColors.background,
      colorScheme: const ColorScheme.light(
        primary: VelvetColors.primary,
        onPrimary: Colors.white,
        secondary: VelvetColors.goldAccent,
        onSecondary: VelvetColors.textPrimary,
        surface: VelvetColors.surface,
        onSurface: VelvetColors.textPrimary,
        outline: VelvetColors.border,
      ),
      textTheme: baseText.copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: VelvetColors.textPrimary,
          letterSpacing: -0.3,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: VelvetColors.textPrimary,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: VelvetColors.textPrimary,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: VelvetColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          height: 1.45,
          color: VelvetColors.textSecondary,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          height: 1.35,
          color: VelvetColors.textSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: VelvetColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: VelvetColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VelvetColors.surface,
        hintStyle: const TextStyle(color: VelvetColors.textSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VelvetColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VelvetColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VelvetColors.primary, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VelvetColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VelvetColors.primary,
          side: const BorderSide(color: VelvetColors.border, width: 1.3),
          backgroundColor: VelvetColors.surface,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return VelvetColors.primary;
          }
          return const Color(0xFFDFD5D8);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}