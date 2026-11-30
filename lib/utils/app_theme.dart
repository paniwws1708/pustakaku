import 'package:flutter/material.dart';

/// Tema PustakaKu: hijau sage + pink soft.
class AppTheme {
  static const hijau = Color(0xFF4E9F7D);
  static const hijauMuda = Color(0xFFDDF3E7);
  static const pink = Color(0xFFE07A9B);
  static const pinkMuda = Color(0xFFFCE4EC);
  static const pinkGradien = Color(0xFFF4A6BC);
  static const latar = Color(0xFFFFF7F9);
  static const teksGelap = Color(0xFF2F4A3F);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: hijau).copyWith(
      primary: hijau,
      onPrimary: Colors.white,
      primaryContainer: hijauMuda,
      onPrimaryContainer: const Color(0xFF1F5A41),
      secondary: pink,
      onSecondary: Colors.white,
      secondaryContainer: pinkMuda,
      onSecondaryContainer: const Color(0xFF7A2A47),
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: latar,
      appBarTheme: const AppBarTheme(
        backgroundColor: latar,
        foregroundColor: teksGelap,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: teksGelap),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFF3DDE4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8D3DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8D3DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: hijau, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: pink),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: pink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: const BorderSide(color: Color(0xFFE8D3DB)),
        selectedColor: hijauMuda,
        backgroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: pinkMuda,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? pink : Colors.grey),
        ),
      ),
    );
  }
}
