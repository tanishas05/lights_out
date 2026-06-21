import 'package:flutter/material.dart';

class AppTheme {
  // Palette
  static const Color bgDeep = Color(0xFF0A0A0F);
  static const Color bgCard = Color(0xFF13131A);
  static const Color bgSurface = Color(0xFF1C1C27);
  static const Color accentOn = Color(0xFFFFE566);   // bright yellow — light ON
  static const Color accentOff = Color(0xFF1E1E2E);  // dark — light OFF
  static const Color accentGlow = Color(0xFFFFD700);
  static const Color accentPurple = Color(0xFF7C5CBF);
  static const Color textPrimary = Color(0xFFF2F2F2);
  static const Color textSecondary = Color(0xFF888899);
  static const Color success = Color(0xFF4ADE80);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: accentOn,
          secondary: accentPurple,
          surface: bgCard,
          background: bgDeep,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            color: textPrimary,
            fontSize: 48,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
          headlineMedium: TextStyle(
            color: textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: TextStyle(
            color: textPrimary,
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            color: textSecondary,
            fontSize: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentOn,
            foregroundColor: bgDeep,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
        ),
        useMaterial3: true,
      );
}
