import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Matte Black Theme Colors 🔥
  static const Color primaryColor = Color(0xFF0A0A0A); // Pure matte black
  static const Color accentColor = Color(0xFF1A1A1A); // Smoky black
  static const Color gradientStart = Color(0xFF000000); // Deep black
  static const Color gradientEnd = Color(0xFF1C1C1C); // Smoky grey
  static const Color neonAccent = Color(0xFF00FF88); // Neon green accent
  static const Color backgroundColor = Color(0xFF0D0D0D); // Dark background

  // Light theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      secondary: accentColor,
      surface: Colors.white,
      background: Color(0xFFF0F2F5),
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.black87,
      onBackground: Colors.black87,
    ),
    scaffoldBackgroundColor: const Color(0xFFF0F2F5),
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accentColor,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: neonAccent, // NEON GREEN - SUPER VISIBLE!
        foregroundColor: const Color(0xFF000000), // Black text on neon green
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    ),
  );

  // 🔥 ULTRA DARK THEME - Matte Black with Smoky Gradients
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: neonAccent,
      surface: accentColor,
      background: backgroundColor,
      error: Colors.redAccent,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onSurface: Colors.white70,
      onBackground: Colors.white70,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: neonAccent,
      foregroundColor: Colors.black,
    ),
    cardTheme: CardThemeData(
      color: accentColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: accentColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: neonAccent, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: neonAccent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: neonAccent,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        elevation: 4,
      ),
    ),
  );

  // Message bubble colors - Matte Black Theme 🔥
  static const Color senderBubbleLight = Color(0xFFDCF8C6);
  static const Color receiverBubbleLight = Colors.white;
  static const Color senderBubbleDark = neonAccent; // Neon green sender
  static const Color receiverBubbleDark = accentColor; // Smoky black receiver

  // Status colors
  static const Color sentColor = Colors.grey;
  static const Color deliveredColor = neonAccent;
  static const Color readColor = neonAccent;
  static const Color onlineColor = neonAccent;
}
