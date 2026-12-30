import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MUVEA Events & Productions theme matching the blush-ivory silk & deep wine reference image.
class MuveaTheme {
  static const Color warmIvory = Color(0xFFF3E6DC);
  static const Color warmIvorySoft = Color(0xFFF8EFE8);
  static const Color deepBurgundy = Color(0xFF4E1216);
  static const Color mutedChampagne = Color(0xFFA87E67);
  static const Color softBeige = Color(0xFFE9D6C8);
  static const Color blush = Color(0xFFDEC3B1);
  static const Color productionBlack = Color(0xFF261717);
  static const Color white = Color(0xFFFAF4EE);
  static const Color softBorder = Color(0xFFE2CFC0);
  static const Color secondaryText = Color(0xFF6E5B53);
  static const Color burgundySoft = Color(0xFFEBD8CA);

  static ThemeData get light {
    final baseText = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: productionBlack,
      displayColor: productionBlack,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: warmIvory,
      colorScheme: const ColorScheme.light(
        primary: deepBurgundy,
        secondary: mutedChampagne,
        surface: white,
        onPrimary: white,
        onSecondary: productionBlack,
        onSurface: productionBlack,
        outline: softBorder,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: warmIvory,
        foregroundColor: productionBlack,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 25,
          fontWeight: FontWeight.w500,
          letterSpacing: 4.2,
          color: productionBlack,
        ),
      ),
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 39,
          fontWeight: FontWeight.w500,
          height: 1.04,
          color: productionBlack,
        ),
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 27,
          fontWeight: FontWeight.w500,
          height: 1.12,
          color: productionBlack,
        ),
        titleLarge: GoogleFonts.cormorantGaramond(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: productionBlack,
        ),
        labelMedium: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: productionBlack,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: softBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: softBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: deepBurgundy, width: 1.3),
        ),
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: softBorder),
        ),
      ),
    );
  }
}
