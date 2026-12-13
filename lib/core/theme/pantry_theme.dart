import 'package:flutter/material.dart';

class PantryTheme {
  PantryTheme._();

  static const Color creamBackground = Color(0xFFFAF8F4);
  static const Color warmSurface = Color(0xFFF3EFE6);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color sagePrimary = Color(0xFF4F775D);
  static const Color sageLight = Color(0xFFE7EFEA);
  static const Color darkForest = Color(0xFF1F3A2B);
  static const Color mutedSlate = Color(0xFF5D6B62);
  static const Color borderTone = Color(0xFFE4DDD0);

  // Expiration status colors
  static const Color freshText = Color(0xFF1E6B4B);
  static const Color freshBg = Color(0xFFE5F4EC);

  static const Color soonText = Color(0xFF9E5B00);
  static const Color soonBg = Color(0xFFFFF2DC);

  static const Color expiredText = Color(0xFFA83226);
  static const Color expiredBg = Color(0xFFFDEAE7);

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: sagePrimary,
      brightness: Brightness.light,
      primary: sagePrimary,
      onPrimary: Colors.white,
      primaryContainer: sageLight,
      onPrimaryContainer: darkForest,
      secondary: darkForest,
      onSecondary: Colors.white,
      surface: creamBackground,
      onSurface: darkForest,
      surfaceContainerHighest: warmSurface,
      outline: borderTone,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: creamBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBackground,
        foregroundColor: darkForest,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderTone, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderTone),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderTone),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: sagePrimary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: expiredText, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: expiredText, width: 1.8),
        ),
        labelStyle: const TextStyle(color: mutedSlate),
        hintStyle: const TextStyle(color: mutedSlate),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: darkForest,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkForest,
          side: const BorderSide(color: borderTone),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: darkForest,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardSurface,
        selectedColor: sageLight,
        side: const BorderSide(color: borderTone),
        labelStyle: const TextStyle(
          color: darkForest,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(color: borderTone, thickness: 1),
    );
  }
}
