import 'package:flutter/material.dart';

/// Platform system fonts (San Francisco on iOS, Roboto on Android) via Material
/// typography — no bundled custom family.
abstract final class AppTypography {
  static TextTheme _withColors(TextTheme base, Brightness brightness) {
    final onSurface = brightness == Brightness.light
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFE8ECE9);
    final body = brightness == Brightness.light
        ? const Color(0xFF333333)
        : const Color(0xFFE8ECE9);
    final muted = brightness == Brightness.light
        ? const Color(0xFF333333)
        : const Color(0xFFB8C0BC);

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(color: onSurface),
      headlineMedium: base.headlineMedium?.copyWith(color: onSurface),
      titleLarge: base.titleLarge?.copyWith(color: onSurface),
      titleMedium: base.titleMedium?.copyWith(color: onSurface),
      titleSmall: base.titleSmall?.copyWith(color: onSurface),
      bodyLarge: base.bodyLarge?.copyWith(color: body),
      bodyMedium: base.bodyMedium?.copyWith(color: muted),
      bodySmall: base.bodySmall?.copyWith(color: muted),
      labelLarge: base.labelLarge?.copyWith(color: onSurface),
      labelMedium: base.labelMedium?.copyWith(
        color: brightness == Brightness.light ? onSurface : muted,
      ),
    );
  }

  static TextTheme platformTextTheme(Brightness brightness) {
    final base = brightness == Brightness.light
        ? ThemeData.light(useMaterial3: true).textTheme
        : ThemeData.dark(useMaterial3: true).textTheme;
    return _withColors(base, brightness);
  }

  static TextTheme get lightTextTheme =>
      platformTextTheme(Brightness.light);

  static TextTheme get darkTextTheme =>
      platformTextTheme(Brightness.dark);
}