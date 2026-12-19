import 'package:flutter/material.dart';

/// Fizoo brand theme — change colors here, whole app updates.
/// Brand: Maroon + Gold (chosen logo), cream premium background.
class AppColors {
  static const maroon = Color(0xFF7C2D12);
  static const maroonDark = Color(0xFF5C1F0B);
  static const gold = Color(0xFFFDE68A);
  static const goldDeep = Color(0xFFB8860B);
  static const cream = Color(0xFFF6F1E7);
  static const creamCard = Color(0xFFFFF8EC);
  static const ink = Color(0xFF1A1512);
  static const muted = Color(0xFF7A6F63);
  static const whatsapp = Color(0xFF25D366);
}

ThemeData fizooTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.maroon,
    brightness: brightness,
    surface: dark ? const Color(0xFF171210) : AppColors.cream,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF171210) : AppColors.cream,
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF171210) : AppColors.cream,
      foregroundColor: dark ? AppColors.cream : AppColors.ink,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF241B16) : AppColors.creamCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF241B16) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.muted.withValues(alpha: .35)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.muted.withValues(alpha: .35)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

/// Serif style for headings / brand (premium look like the reference videos).
TextStyle serif(double size, {Color? color, FontWeight weight = FontWeight.w500}) =>
    TextStyle(fontFamily: 'Georgia', fontSize: size, color: color, fontWeight: weight);
