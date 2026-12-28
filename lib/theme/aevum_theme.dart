import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AevumTheme {
  static const Color ivory = Color(0xFFFAF7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color champagne = Color(0xFFF1EBE2);
  static const Color borderWarm = Color(0xFFE3DBD0);
  static const Color espresso = Color(0xFF1E1A17);
  static const Color umber = Color(0xFF665C53);
  static const Color umberLight = Color(0xFF877C72);
  static const Color roseGold = Color(0xFF964F5B);
  static const Color roseBlush = Color(0xFFF5EAEC);

  static ThemeData get light {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ivory,
      colorScheme: const ColorScheme.light(
        primary: roseGold,
        secondary: espresso,
        surface: surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: espresso,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: espresso,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: 3,
          color: espresso,
        ),
      ),
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 38,
          fontWeight: FontWeight.w600,
          height: 1.08,
          color: espresso,
        ),
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: espresso,
        ),
        titleLarge: GoogleFonts.cormorantGaramond(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: espresso,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderWarm),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderWarm),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: roseGold, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ivory,
        indicatorColor: roseBlush,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? roseGold : umber,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? roseGold : umber, size: 22);
        }),
      ),
    );
  }
}
