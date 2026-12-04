import 'package:flutter/material.dart';

/// Typography uses bundled [Inter] (no google_fonts — avoids iOS native FFI issues).
abstract final class AppTypography {
  static const _family = 'Inter';

  static const TextTheme lightTextTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: _family,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: Color(0xFF1A1A1A),
    ),
    headlineMedium: TextStyle(
      fontFamily: _family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: Color(0xFF1A1A1A),
    ),
    titleLarge: TextStyle(
      fontFamily: _family,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: Color(0xFF1A1A1A),
    ),
    titleMedium: TextStyle(
      fontFamily: _family,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFF1A1A1A),
    ),
    titleSmall: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFF1A1A1A),
    ),
    bodyLarge: TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFF333333),
    ),
    bodyMedium: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFF333333),
    ),
    bodySmall: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.35,
      color: Color(0xFF333333),
    ),
    labelLarge: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: Color(0xFF1A1A1A),
    ),
    labelMedium: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
      color: Color(0xFF1A1A1A),
    ),
  );

  static const TextTheme darkTextTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: _family,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: Color(0xFFE8ECE9),
    ),
    headlineMedium: TextStyle(
      fontFamily: _family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: Color(0xFFE8ECE9),
    ),
    titleLarge: TextStyle(
      fontFamily: _family,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: Color(0xFFE8ECE9),
    ),
    titleMedium: TextStyle(
      fontFamily: _family,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFFE8ECE9),
    ),
    titleSmall: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFFE8ECE9),
    ),
    bodyLarge: TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFFE8ECE9),
    ),
    bodyMedium: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFFB8C0BC),
    ),
    bodySmall: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.35,
      color: Color(0xFFB8C0BC),
    ),
    labelLarge: TextStyle(
      fontFamily: _family,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: Color(0xFFE8ECE9),
    ),
    labelMedium: TextStyle(
      fontFamily: _family,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
      color: Color(0xFFB8C0BC),
    ),
  );
}