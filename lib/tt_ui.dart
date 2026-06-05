import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TTColors {
  static const primary = Color(0xFF8E6CEF);
  static const primaryLight = Color(0xFFB8A4FF);

  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF8F5FC);
  static const navPill = Color(0xFFF5F5FA);
  static const accentLight = Color(0xFFF3EEFF);

  static const textDark = Color(0xFF1E1E1E);
  static const textMuted = Color(0xFF777777);
  static const textLight = Color(0xFFB0B0B0);

  static const border = Color(0xFFEAEAEA);

  // DARK
  static const darkBg = Color(0xFF0D0818);
  static const darkSurface = Color(0xFF1C1C1E);
  static const darkCard = Color(0xFF232326);
  static const darkBorder = Color(0xFF323236);

  static const darkText = Color(0xFFF5F5F5);
  static const darkMuted = Color(0xFF9E9E9E);
}

class TTText {
  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = Colors.black,
    double spacing = 0,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
    );
  }

  static TextStyle display({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = Colors.black,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle label({
    double size = 12,
    FontWeight weight = FontWeight.w600,
    Color color = Colors.black,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0.4,
    );
  }
}