import 'package:admin/theme/app_radius.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const _buttonStyle = ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
    ),
  );

  static final data = ThemeData(
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2856C8),
      primaryContainer: Color(0xFFE2E9FA),
      onPrimaryContainer: Color(0xFF2149AD),
      surface: Color(0xFFF6F8F3),
      surfaceContainer: Color(0xFFE9ECE5),
      surfaceContainerLowest: Colors.white,
      onSurface: Color(0xFF1A1D18),
      onSurfaceVariant: Color(0xFF536057),
      outline: Color(0xFF707D6B),
      outlineVariant: Color(0xFFD1D8CE),
      error: Color(0xFFA34339),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: _buttonStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: _buttonStyle),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
    ),
  );
}
