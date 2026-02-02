import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF0F1C24) : const Color(0xFFF4F6F8);
    final accent = const Color(0xFF5AD2C7);
    final textColor = isDark ? Colors.white : const Color(0xFF0D1B2A);

    final textTheme = GoogleFonts.manropeTextTheme().apply(
      bodyColor: textColor,
      displayColor: textColor,
    );

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: baseColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF132733) : Colors.white,
        foregroundColor: textColor,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      textTheme: textTheme,
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? const Color(0xFF1F3543) : Colors.white,
        selectedColor: accent.withValues(alpha: 0.3),
        labelStyle: textTheme.labelLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: const Color(0xFF082026),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF14232E) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: textColor.withValues(alpha: 0.6)),
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF172B38) : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
