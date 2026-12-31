import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Web Brand & Accent Palette (ITOMS)
  static const Color primaryBlue = Color(0xFF1090F0);
  static const Color primaryBlueDark = Color(0xFF0B6FC4);
  static const Color primaryBlueFocus = Color(0xFF2F93F7);
  static const Color primaryBlueLight = Color(0xFFD9EDFF);
  static const Color primaryBlueTint = Color(0xFFEEF7FF);
  static const Color appAccentBlue = Color(0xFF1F82E5);
  static const Color appAccentTint = Color(0xFFE9F3FC);
  static const Color merchantHeaderTint = Color(0xFFF4F9FE);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color activeHighlightBlue = Color(0xFFEEF7FF);

  // Web Neutral Backgrounds & Borders
  static const Color backgroundColor = Color(0xFFF6F7F9);
  static const Color pageWrapperBg = Color(0xFFF9FAFC);
  static const Color surfaceTint = Color(0xFFF6F7F9);
  static const Color cardBackgroundColor = Colors.white;
  static const Color borderColor = Color(0xFFDDE0E7);
  static const Color dividerColor = Color(0xFFECEEF2);
  static const Color overviewBorderColor = Color(0xFFE1E1E1);
  static const Color inputFillColor = Colors.white;

  // Web Ink Text Scale
  static const Color textHeading = Color(0xFF181B24);
  static const Color textCardHeading = Color(0xFF202224);
  static const Color textPrimary = Color(0xFF2A2F3B);
  static const Color textBody = Color(0xFF3E4453);
  static const Color textSub = Color(0xFF425166);
  static const Color textNavParent = Color(0xFF515869);
  static const Color textSecondary = Color(0xFF6B7385);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textPlaceholder = Color(0xFF9199A9);
  static const Color chevronColor = Color(0xFFC3C8D3);

  // Web Semantic Colors
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successText = Color(0xFF047857);
  static const Color danger = Color(0xFFEF4444);
  static const Color errorText = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color dangerText = Color(0xFFB91C1C);

  // Typography Helpers matching Web (Plus Jakarta Sans headings + Inter UI)
  static TextStyle headingStyle({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w800,
    Color color = textHeading,
    double letterSpacing = -0.65,
    double height = 1.25,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle modalTitleStyle({
    double fontSize = 17,
    FontWeight fontWeight = FontWeight.w700,
    Color color = textHeading,
    double letterSpacing = -0.4,
    double height = 1.375,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle monoStyle({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    Color color = textBody,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryBlue,
      dividerColor: dividerColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: appAccentBlue,
        error: errorText,
        surface: cardBackgroundColor,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displaySmall: GoogleFonts.plusJakartaSans(
          color: textHeading,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
          height: 1.25,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          color: textHeading,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.65,
          height: 1.25,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: textHeading,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1.375,
        ),
        titleMedium: GoogleFonts.inter(
          color: textCardHeading,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
        titleSmall: GoogleFonts.inter(
          color: textBody,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.625,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          color: textBody,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: GoogleFonts.inter(
          color: textBody,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.55,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textBody,
          backgroundColor: Colors.white,
          side: const BorderSide(color: borderColor),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlueFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
        labelStyle: GoogleFonts.inter(
          color: textBody,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.inter(
          color: textPlaceholder,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBackgroundColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderColor, width: 1),
        ),
      ),
    );
  }
}
