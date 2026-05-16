import 'package:flutter/material.dart';

class AppTheme {
  // Light theme colors
  static const Color _primaryColorLight = Color(0xFF007AFF);
  static const Color _secondaryColorLight = Color(0xFF5856D6);
  static const Color _backgroundColorLight = Color(0xFFF2F2F7);
  static const Color _surfaceColorLight = Color(0xFFFFFFFF);
  static const Color _errorColorLight = Color(0xFFFF3B30);
  static const Color _successColorLight = Color(0xFF34C759);
  static const Color _warningColorLight = Color(0xFFFF9500);
  static const Color _textColorLight = Color(0xFF000000);
  static const Color _textSecondaryColorLight = Color(0xFF8E8E93);

  // Dark theme colors
  static const Color _primaryColorDark = Color(0xFF0A84FF);
  static const Color _secondaryColorDark = Color(0xFF5E5CE6);
  static const Color _backgroundColorDark = Color(0xFF000000);
  static const Color _surfaceColorDark = Color(0xFF1C1C1E);
  static const Color _errorColorDark = Color(0xFFFF453A);
  static const Color _textColorDark = Color(0xFFFFFFFF);
  static const Color _textSecondaryColorDark = Color(0xFF8E8E93);

  // Light theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _primaryColorLight,
        secondary: _secondaryColorLight,
        surface: _surfaceColorLight,
        error: _errorColorLight,
      ),
      scaffoldBackgroundColor: _backgroundColorLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: _surfaceColorLight,
        foregroundColor: _textColorLight,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: _surfaceColorLight,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: _primaryColorLight,
        textTheme: ButtonTextTheme.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColorLight,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: _textColorLight,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: _textColorLight,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: _textColorLight,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: _textColorLight,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: _textColorLight,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: _textSecondaryColorLight,
        ),
      ),
      iconTheme: const IconThemeData(
        color: _textColorLight,
        size: 24,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFC6C6C8),
        thickness: 0.5,
        space: 0,
      ),
    );
  }

  // Dark theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: _primaryColorDark,
        secondary: _secondaryColorDark,
        surface: _surfaceColorDark,
        error: _errorColorDark,
      ),
      scaffoldBackgroundColor: _backgroundColorDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: _surfaceColorDark,
        foregroundColor: _textColorDark,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: _surfaceColorDark,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: _primaryColorDark,
        textTheme: ButtonTextTheme.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColorDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: _textColorDark,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: _textColorDark,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: _textColorDark,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: _textColorDark,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: _textColorDark,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: _textSecondaryColorDark,
        ),
      ),
      iconTheme: const IconThemeData(
        color: _textColorDark,
        size: 24,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF38383A),
        thickness: 0.5,
        space: 0,
      ),
    );
  }

  // Success color
  static Color get successColor => _successColorLight;

  // Warning color
  static Color get warningColor => _warningColorLight;

  // Error color
  static Color get errorColor => _errorColorLight;

  // Info color
  static Color get infoColor => _primaryColorLight;
}