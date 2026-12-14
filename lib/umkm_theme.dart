import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

abstract final class UmkmColors {
  static const forest = Color(0xFF064E3B);
  static const jade = Color(0xFF0B6B50);
  static const gold = Color(0xFFB4832E);
  static const canvas = Color(0xFFF6F9F7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFEDF4F0);
  static const ink = Color(0xFF111A16);
  static const muted = Color(0xFF526159);
  static const outline = Color(0xFFD0DFD7);
  static const success = Color(0xFF0B6B50);
  static const warning = Color(0xFFB45309);
  static const warningContainer = Color(0xFFFEF3C7);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const successContainer = Color(0xFFD8F3E8);
}

abstract final class UmkmTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: UmkmColors.forest,
      onPrimary: Colors.white,
      primaryContainer: UmkmColors.jade,
      onPrimaryContainer: Color(0xFFA7F3D0),
      secondary: Color(0xFF3A5F52),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD8EFE5),
      onSecondaryContainer: Color(0xFF0D3B2E),
      tertiary: UmkmColors.gold,
      onTertiary: Colors.white,
      error: UmkmColors.error,
      onError: Colors.white,
      errorContainer: UmkmColors.errorContainer,
      onErrorContainer: Color(0xFF93000A),
      surface: UmkmColors.surface,
      onSurface: UmkmColors.ink,
      onSurfaceVariant: UmkmColors.muted,
      outline: Color(0xFF64756D),
      outlineVariant: UmkmColors.outline,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: UmkmColors.surfaceLow,
      surfaceContainer: Color(0xFFE4EDE8),
      surfaceContainerHigh: Color(0xFFDCE7E1),
      surfaceContainerHighest: Color(0xFFD4E0DA),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: UmkmColors.canvas,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: UmkmColors.canvas,
        foregroundColor: UmkmColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: UmkmColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: UmkmColors.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: UmkmColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: UmkmColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: UmkmColors.jade, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: UmkmColors.forest,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: UmkmColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: UmkmColors.outline,
        space: 1,
      ),
    );
  }
}
