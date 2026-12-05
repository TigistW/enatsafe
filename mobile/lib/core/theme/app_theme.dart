import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// EnatSafe visual design tokens matching the mockups:
/// purple palette, Poppins headings, Inter body text, rounded cards, pill buttons.
class EnatColors {
  EnatColors._();

  // Brand & Surfaces
  static const Color backgroundLavender = Color(0xFFF3EFFB);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color softLavender = Color(0xFFE9DFF8);
  static const Color iconTileBg = Color(0xFFEDE4FA);

  // Purples
  static const Color primaryPurple = Color(0xFF6B28D9);
  static const Color vibrantPurple = Color(0xFF7C3AED);
  static const Color deepPlum = Color(0xFF28124D);
  static const Color midPurple = Color(0xFF53259B);
  static const Color waveLight = Color(0xFFD5C4F2);

  // Accents
  static const Color warmAmber = Color(0xFFF5AD3C);
  static const Color mutedText = Color(0xFF5A4E70);
  static const Color borderLight = Color(0xFFE0D6F0);

  // Semantic
  static const Color dangerRed = Color(0xFFB3261E);
  static const Color sosBackground = Color(0xFF7D1325);
  static const Color sosButtonRed = Color(0xFFEA4646);
  static const Color successGreen = Color(0xFF2D9B63);

  // Calculator Decoy
  static const Color calcBg = Color(0xFF141416);
  static const Color calcButtonDark = Color(0xFF2E2E32);
  static const Color calcOperatorPurple = Color(0xFF7B3FE4);
  static const Color calcMutedText = Color(0xFF9B9BA4);
}

class EnatTheme {
  EnatTheme._();

  static TextStyle headingStyle({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = EnatColors.deepPlum,
    double? height,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle bodyStyle({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = EnatColors.deepPlum,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: EnatColors.backgroundLavender,
      colorScheme: ColorScheme.fromSeed(
        seedColor: EnatColors.primaryPurple,
        primary: EnatColors.primaryPurple,
        secondary: EnatColors.vibrantPurple,
        surface: EnatColors.cardWhite,
        error: EnatColors.dangerRed,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        headlineLarge: headingStyle(size: 32, weight: FontWeight.w700),
        headlineMedium: headingStyle(size: 24, weight: FontWeight.w700),
        headlineSmall: headingStyle(size: 20, weight: FontWeight.w700),
        titleLarge: headingStyle(size: 18, weight: FontWeight.w700),
        titleMedium: headingStyle(size: 16, weight: FontWeight.w600),
        bodyLarge: bodyStyle(size: 16),
        bodyMedium: bodyStyle(size: 14, color: EnatColors.mutedText),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}

