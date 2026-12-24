import 'package:material_ui/material_ui.dart';

import 'app_theme_id.dart';
import 'app_theme_tokens.dart';
import 'themes/lantern_night.dart';
import 'themes/living_zellij.dart';
import 'themes/pulse_grove.dart';

/// Builds [ThemeData] from a named UX system.
/// Change [AppThemeId] in DI / [DarbApp] — screens keep using tokens.
abstract final class AppTheme {
  static AppThemeTokens tokensFor(AppThemeId id) => switch (id) {
        AppThemeId.lanternNight => lanternNightTokens,
        AppThemeId.pulseGrove => pulseGroveTokens,
        AppThemeId.livingZellij => livingZellijTokens,
      };

  static ThemeData build(AppThemeId id) {
    final tokens = tokensFor(id);
    final scheme = ColorScheme(
      brightness: _isDark(tokens) ? Brightness.dark : Brightness.light,
      primary: tokens.lantern,
      onPrimary: _isDark(tokens) ? const Color(0xFF1A1408) : tokens.sky,
      secondary: tokens.lantern,
      onSecondary: _isDark(tokens) ? const Color(0xFF1A1408) : tokens.sky,
      error: const Color(0xFFCF6679),
      onError: tokens.ink,
      surface: tokens.surface,
      onSurface: tokens.ink,
    );

    final radius = BorderRadius.circular(tokens.radius);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.sky,
      extensions: [tokens],
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: tokens.ink,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: tokens.ink,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: tokens.ink),
        bodySmall: TextStyle(color: tokens.muted),
        labelLarge: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.fieldFill,
        hintStyle: TextStyle(color: tokens.muted),
        labelStyle: TextStyle(color: tokens.muted),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: tokens.surfaceBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: tokens.surfaceBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: tokens.lantern, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.lantern,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: tokens.surfaceBorder),
        ),
      ),
    );
  }

  static bool _isDark(AppThemeTokens tokens) =>
      ThemeData.estimateBrightnessForColor(tokens.sky) == Brightness.dark;
}
