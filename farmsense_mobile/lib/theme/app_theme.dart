import 'package:flutter/material.dart';

/// Farm-themed color palette
class FarmColors {
  // Primary colors - green theme
  static const Color primaryGreen = Color(0xFF2D5016);
  static const Color lightGreen = Color(0xFF7CB342);
  static const Color accentGreen = Color(0xFF558B2F);

  // Secondary colors - earthy tones
  static const Color brown = Color(0xFF795548);
  static const Color lightBrown = Color(0xD7CCC8);
  static const Color darkBrown = Color(0xFF4E342E);

  // Soil colors
  static const Color soil = Color(0xFF6D4C41);
  static const Color lightSoil = Color(0xFFBCAAA4);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color orange = Color(0xFFFF9800); // Added for gradient
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF42A5F5);

  // Neutral colors
  static const Color dark = Color(0xFF1A1A1A);
  static const Color light = Color(0xFFFAFAFA);
  static const Color grey = Color(0xFF757575);
  static const Color lightGrey = Color(0xFFE0E0E0);

  // Health status colors
  static const Color healthy = Color(0xFF4CAF50);
  static const Color sick = Color(0xFFE53935);
  static const Color recovering = Color(0xFFFFA726);
  static const Color quarantine = Color(0xFF9C27B0);
}

/// App theme configuration
class AppTheme {
  /// Light theme
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Color scheme
      colorScheme: ColorScheme.light(
        primary: FarmColors.primaryGreen,
        onPrimary: Colors.white,
        primaryContainer: FarmColors.lightGreen,
        onPrimaryContainer: FarmColors.primaryGreen,
        secondary: FarmColors.brown,
        onSecondary: Colors.white,
        secondaryContainer: FarmColors.lightBrown,
        onSecondaryContainer: FarmColors.darkBrown,
        error: FarmColors.error,
        onError: Colors.white,
        errorContainer: FarmColors.error.withOpacity(0.1),
        onErrorContainer: FarmColors.error,
        outline: FarmColors.grey,
        surface: Colors.white,
        onSurface: FarmColors.dark,
        surfaceContainerHighest: FarmColors.lightGrey,
      ),

      // Scaffold background
      scaffoldBackgroundColor: FarmColors.light,

      // App bar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      // Card theme
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
      ),

      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FarmColors.primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),

      // Text button theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FarmColors.primaryGreen,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FarmColors.lightGrey.withOpacity(0.3),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: FarmColors.lightGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: FarmColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: FarmColors.primaryGreen,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: FarmColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: FarmColors.error, width: 2),
        ),
        hintStyle: TextStyle(color: FarmColors.grey.withOpacity(0.6)),
        labelStyle: const TextStyle(color: FarmColors.primaryGreen),
      ),

      // Text theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: FarmColors.dark,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: FarmColors.dark,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: FarmColors.dark,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: FarmColors.dark,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: FarmColors.dark,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: FarmColors.dark,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: FarmColors.dark,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: FarmColors.dark,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: FarmColors.grey,
        ),
      ),

      // Dialog theme
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Bottom sheet theme
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),

      // Floating Action Button theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  /// Dark theme
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color scheme
      colorScheme: ColorScheme.dark(
        primary: FarmColors.lightGreen,
        onPrimary: FarmColors.primaryGreen,
        primaryContainer: FarmColors.primaryGreen,
        onPrimaryContainer: FarmColors.lightGreen,
        secondary: FarmColors.lightBrown,
        onSecondary: FarmColors.darkBrown,
        secondaryContainer: FarmColors.brown,
        onSecondaryContainer: FarmColors.lightBrown,
        error: FarmColors.error,
        onError: Colors.white,
        errorContainer: FarmColors.error.withOpacity(0.2),
        onErrorContainer: Colors.white,
        outline: FarmColors.grey,
        surface: const Color(0xFF1E1E1E),
        onSurface: Colors.white,
        surfaceContainerHighest: const Color(0xFF2A2A2A),
      ),

      // Scaffold background
      scaffoldBackgroundColor: const Color(0xFF121212),

      // App bar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      // Card theme
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: const Color(0xFF1E1E1E),
      ),

      // Text theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: Colors.white,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: Colors.white,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: Colors.white70,
        ),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: FarmColors.lightGreen, width: 2),
        ),
      ),

      // Floating Action Button theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: FarmColors.lightGreen,
        foregroundColor: FarmColors.primaryGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// Extension to easily manipulate colors
extension ColorExtension on Color {
  /// Darken the color by [amount] (0-1)
  Color darker([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  /// Lighten the color by [amount] (0-1)
  Color lighter([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}
