import 'package:fintrack_app/theme/app_typography.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Brand colors shared across light and dark themes.
abstract final class AppColors {
  static const brandDark = Color(0xFF005341);
  static const brandGreen = Color(0xFF43A047);
  static const headerGradient = [brandDark, brandGreen];

  static const lightScaffold = Color(0xFFFFFFFF);
  static const darkScaffold = Color(0xFF0B0E0D);
  static const darkSurface = Color(0xFF141917);
  static const darkCard = Color(0xFF1E2421);
  static const darkDivider = Color(0xFF2E3531);
  static const darkOnSurface = Color(0xFFF2F5F3);
  static const darkMuted = Color(0xFF9AA8A1);
}

class AppThemes {
  static const _fontFamily = 'Inter';

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: _fontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brandGreen,
      brightness: Brightness.light,
      primary: AppColors.brandDark,
      onPrimary: Colors.white,
      secondary: AppColors.brandGreen,
      surface: AppColors.lightScaffold,
      onSurface: Color(0xFF1A1A1A),
      surfaceTint: Colors.transparent,
    ),
    scaffoldBackgroundColor: AppColors.lightScaffold,
    canvasColor: AppColors.lightScaffold,
    textTheme: AppTypography.lightTextTheme,
    primaryTextTheme: AppTypography.lightTextTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.brandDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        fontFamily: _fontFamily,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerColor: Colors.black12,
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: AppTypography.lightTextTheme.titleLarge,
      contentTextStyle: AppTypography.lightTextTheme.bodyMedium,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.brandGreen,
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandGreen,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brandGreen,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: _fontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brandGreen,
      brightness: Brightness.dark,
      primary: AppColors.brandGreen,
      onPrimary: Colors.white,
      secondary: AppColors.brandGreen,
      surface: AppColors.darkScaffold,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkMuted,
      surfaceContainerHighest: AppColors.darkCard,
      surfaceTint: Colors.transparent,
      outline: AppColors.darkDivider,
    ),
    scaffoldBackgroundColor: AppColors.darkScaffold,
    canvasColor: AppColors.darkScaffold,
    textTheme: AppTypography.darkTextTheme,
    primaryTextTheme: AppTypography.darkTextTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.brandDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        fontFamily: _fontFamily,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.darkCard,
      elevation: 2,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    dividerColor: AppColors.darkDivider,
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      titleTextStyle: AppTypography.darkTextTheme.titleLarge,
      contentTextStyle: AppTypography.darkTextTheme.bodyMedium,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.brandGreen,
      textColor: Color(0xFFE8ECE9),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      fillColor: Colors.transparent,
      hintStyle: const TextStyle(color: AppColors.darkMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.brandGreen, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandGreen,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brandGreen,
    ),
    iconTheme: const IconThemeData(color: Color(0xFFE8ECE9)),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.brandGreen,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkScaffold,
      modalBackgroundColor: AppColors.darkScaffold,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.darkCard,
      contentTextStyle: const TextStyle(color: Color(0xFFE8ECE9)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.brandGreen,
      foregroundColor: Colors.white,
    ),
  );
}