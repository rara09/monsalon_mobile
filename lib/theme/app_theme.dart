import 'package:flutter/material.dart';

class AppTheme {
  static const Color backgroundColor = Color(0xFF2B0E17); // very dark burgundy
  static const Color panelColor = Color(0xFF3E2630);
  static const Color cardColor = Color(0xFF402431);
  static const Color accentPink = Color(0xFFFF3E86);
  static const Color accentGreen = Color(0xFF2ECC71);

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundColor,
    primaryColor: accentPink,
    colorScheme: ColorScheme.dark(
      primary: accentPink,
      secondary: accentGreen,
      surface: panelColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      bodyLarge: TextStyle(color: Colors.white70),
      bodyMedium: TextStyle(color: Colors.white60),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentPink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
