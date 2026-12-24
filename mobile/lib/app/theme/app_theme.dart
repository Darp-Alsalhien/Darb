import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/darb_metrics.dart';
import 'app_theme_id.dart';
import 'app_theme_tokens.dart';
import 'darb_fonts.dart';
import 'themes/lantern_night.dart';
import 'themes/living_zellij.dart';
import 'themes/pulse_grove.dart';
import 'themes/sanctuary_day.dart';
import 'themes/sanctuary_night.dart';

/// Builds [ThemeData] from a named UX system.
/// Change [AppThemeId] in DI / [DarbApp] — screens keep using tokens.
abstract final class AppTheme {
  static AppThemeTokens tokensFor(AppThemeId id) => switch (id) {
        AppThemeId.lanternNight => lanternNightTokens,
        AppThemeId.pulseGrove => pulseGroveTokens,
        AppThemeId.livingZellij => livingZellijTokens,
        AppThemeId.sanctuaryDay => sanctuaryDayTokens,
        AppThemeId.sanctuaryNight => sanctuaryNightTokens,
      };

  /// [locale] selects the Arabic display face. Defaults to Latin display.
  /// Tests call this with a single positional [id].
  static ThemeData build(AppThemeId id, {Locale? locale}) {
    final tokens = tokensFor(id);
    final dark = _isDark(tokens);
    final arabic = locale?.languageCode == 'ar';
    final scheme = _colorScheme(tokens, dark);
    final platformFamily = _platformFontFamily(scheme, dark);
    final textTheme = _textTheme(tokens, arabic, platformFamily);
    final controlRadius = BorderRadius.circular(
      tokens.radius >= DarbRadius.card ? DarbRadius.control : tokens.radius,
    );
    final cardRadius = BorderRadius.circular(tokens.radius);
    final overlay = SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: tokens.surface,
      systemNavigationBarIconBrightness:
          dark ? Brightness.light : Brightness.dark,
    );

    final disabledFg = tokens.muted;
    final disabledBg = tokens.sunken;

    ButtonStyle filledStyle = FilledButton.styleFrom(
      backgroundColor: tokens.lantern,
      foregroundColor: tokens.onLantern,
      disabledBackgroundColor: disabledBg,
      disabledForegroundColor: disabledFg,
      minimumSize: const Size(64, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
      textStyle: textTheme.labelLarge,
      foregroundBuilder: _centerForeground,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.sky,
      canvasColor: tokens.surface,
      fontFamily: platformFamily,
      disabledColor: disabledFg,
      dividerColor: tokens.surfaceBorder,
      extensions: [tokens],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: tokens.ink, size: 24),
      primaryIconTheme: IconThemeData(color: tokens.onLantern, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
        shadowColor: const Color(0x00000000),
        centerTitle: false,
        systemOverlayStyle: overlay,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: tokens.ink, size: 24),
        actionsIconTheme: IconThemeData(color: tokens.ink, size: 24),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.fieldFill,
        hintStyle: textTheme.bodyLarge?.copyWith(color: tokens.muted),
        labelStyle: textTheme.bodyLarge?.copyWith(color: tokens.muted),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
          final focused = states.contains(WidgetState.focused);
          return (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: focused ? tokens.lantern : tokens.muted,
            fontWeight: FontWeight.w500,
            fontFamily: platformFamily,
          );
        }),
        helperStyle: textTheme.bodySmall?.copyWith(color: tokens.muted),
        errorStyle: textTheme.bodySmall?.copyWith(color: tokens.danger),
        prefixIconColor: tokens.muted,
        suffixIconColor: tokens.muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.outline),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.outline.withValues(alpha: 0.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.lantern, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: tokens.danger, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.lantern,
          disabledForegroundColor: disabledFg,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: tokens.outline),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: textTheme.labelLarge,
          foregroundBuilder: _centerForeground,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.lantern,
          disabledForegroundColor: disabledFg,
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
          foregroundBuilder: _centerForeground,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: tokens.ink,
          disabledForegroundColor: disabledFg,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledFg;
            if (states.contains(WidgetState.selected)) return tokens.onLantern;
            return tokens.ink;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledBg;
            if (states.contains(WidgetState.selected)) return tokens.lantern;
            return tokens.sunken;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: tokens.outline)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: controlRadius),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.lantern,
        foregroundColor: tokens.onLantern,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        modalBackgroundColor: tokens.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: tokens.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DarbRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.sky),
        actionTextColor: tokens.goldInk,
        disabledActionTextColor: tokens.muted,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.sunken,
        selectedColor: tokens.lantern,
        disabledColor: disabledBg,
        labelStyle: textTheme.labelMedium?.copyWith(color: tokens.ink),
        secondaryLabelStyle:
            textTheme.labelMedium?.copyWith(color: tokens.onLantern),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: BorderSide(color: tokens.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DarbRadius.pill),
        ),
        checkmarkColor: tokens.onLantern,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: tokens.ink,
        textColor: tokens.ink,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: tokens.muted),
        minVerticalPadding: 12,
        minTileHeight: 56,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.surfaceBorder,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return tokens.muted;
          if (states.contains(WidgetState.selected)) return tokens.onLantern;
          return tokens.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return tokens.sunken;
          if (states.contains(WidgetState.selected)) return tokens.lantern;
          return tokens.outline;
        }),
        trackOutlineColor: WidgetStatePropertyAll(tokens.outline),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return tokens.sunken;
          if (states.contains(WidgetState.selected)) return tokens.lantern;
          return tokens.surface;
        }),
        checkColor: WidgetStatePropertyAll(tokens.onLantern),
        side: BorderSide(color: tokens.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.lantern,
        linearTrackColor: tokens.sunken,
        circularTrackColor: tokens.sunken,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyLarge,
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(tokens.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: cardRadius),
          ),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(tokens.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: cardRadius),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        textStyle: textTheme.bodyLarge,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        headerBackgroundColor: tokens.lantern,
        headerForegroundColor: tokens.onLantern,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return tokens.muted;
          if (states.contains(WidgetState.selected)) return tokens.onLantern;
          return tokens.ink;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.lantern;
          return const Color(0x00000000);
        }),
        todayForegroundColor: WidgetStatePropertyAll(tokens.lantern),
        todayBorder: BorderSide(color: tokens.lantern),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.onLantern;
          return tokens.ink;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.lantern;
          return const Color(0x00000000);
        }),
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: tokens.surface,
        hourMinuteColor: tokens.sunken,
        hourMinuteTextColor: tokens.ink,
        dialBackgroundColor: tokens.sunken,
        dialHandColor: tokens.lantern,
        dialTextColor: tokens.ink,
        entryModeIconColor: tokens.ink,
        dayPeriodColor: tokens.sunken,
        dayPeriodTextColor: tokens.ink,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        height: 72,
        indicatorColor: const Color(0x00000000),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? tokens.lantern : tokens.muted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? tokens.lantern : tokens.muted,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.lantern,
        unselectedLabelColor: tokens.muted,
        indicatorColor: tokens.gold,
        dividerColor: tokens.surfaceBorder,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: DarbMotion.normal,
        decoration: BoxDecoration(
          color: tokens.ink,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: tokens.sky),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: cardRadius),
      ),
    );
  }

  static ColorScheme _colorScheme(AppThemeTokens tokens, bool dark) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    return ColorScheme(
      brightness: brightness,
      primary: tokens.lantern,
      onPrimary: tokens.onLantern,
      primaryContainer: tokens.sunken,
      onPrimaryContainer: tokens.ink,
      secondary: tokens.gold,
      onSecondary: dark ? tokens.onLantern : tokens.ink,
      secondaryContainer: tokens.sunken,
      onSecondaryContainer: tokens.ink,
      tertiary: tokens.info,
      onTertiary: tokens.surface,
      tertiaryContainer: tokens.infoBg,
      onTertiaryContainer: tokens.info,
      error: tokens.danger,
      onError: dark ? tokens.sky : tokens.surface,
      errorContainer: tokens.dangerBg,
      onErrorContainer: tokens.danger,
      surface: tokens.surface,
      onSurface: tokens.ink,
      onSurfaceVariant: tokens.muted,
      surfaceDim: tokens.sunken,
      surfaceBright: tokens.surface,
      surfaceContainerLowest: tokens.sky,
      surfaceContainerLow: tokens.surface,
      surfaceContainer: tokens.surface,
      surfaceContainerHigh: tokens.sunken,
      surfaceContainerHighest: tokens.sunken,
      outline: tokens.outline,
      outlineVariant: tokens.surfaceBorder,
      shadow: tokens.shadow,
      scrim: tokens.ink.withValues(alpha: 0.45),
      inverseSurface: tokens.ink,
      onInverseSurface: tokens.sky,
      inversePrimary: tokens.gold,
      surfaceTint: const Color(0x00000000),
    );
  }

  static String? _platformFontFamily(ColorScheme scheme, bool dark) {
    final typography = Typography.material2021(
      platform: defaultTargetPlatform,
      colorScheme: scheme,
    );
    final theme = dark ? typography.white : typography.black;
    return theme.bodyMedium?.fontFamily;
  }

  static TextTheme _textTheme(
    AppThemeTokens tokens,
    bool arabic,
    String? platformFamily,
  ) {
    final spacing = arabic ? 0.0 : null;
    TextStyle display({
      required double latin,
      required double arabicSize,
      required FontWeight weight,
      required double latinHeight,
    }) {
      final size = arabic ? arabicSize : latin;
      return TextStyle(
        fontFamily: arabic ? DarbFonts.notoNaskhArabic : DarbFonts.cormorant,
        fontFamilyFallback: arabic ? null : DarbFonts.displayFallback,
        fontWeight: weight,
        fontVariations: DarbFonts.wght(weight),
        fontSize: size,
        height: arabic ? 1.45 : latinHeight,
        letterSpacing: arabic ? 0 : 0,
        color: tokens.ink,
      );
    }

    TextStyle body({
      required double size,
      required FontWeight weight,
      Color? color,
      double height = 1.35,
    }) {
      return TextStyle(
        fontFamily: platformFamily,
        fontWeight: weight,
        fontSize: size,
        height: arabic ? 1.45 : height,
        letterSpacing: spacing ?? 0,
        color: color ?? tokens.ink,
      );
    }

    return TextTheme(
      displayLarge: display(
        latin: 40,
        arabicSize: 36,
        weight: FontWeight.w700,
        latinHeight: 1.15,
      ),
      displayMedium: display(
        latin: 32,
        arabicSize: 30,
        weight: FontWeight.w700,
        latinHeight: 1.18,
      ),
      displaySmall: display(
        latin: 28,
        arabicSize: 26,
        weight: FontWeight.w600,
        latinHeight: 1.2,
      ),
      headlineLarge: display(
        latin: 40,
        arabicSize: 36,
        weight: FontWeight.w700,
        latinHeight: 1.15,
      ),
      headlineMedium: display(
        latin: 32,
        arabicSize: 30,
        weight: FontWeight.w700,
        latinHeight: 1.18,
      ),
      headlineSmall: display(
        latin: 28,
        arabicSize: 26,
        weight: FontWeight.w600,
        latinHeight: 1.2,
      ),
      titleLarge: display(
        latin: 24,
        arabicSize: 22,
        weight: FontWeight.w600,
        latinHeight: 1.25,
      ),
      titleMedium: body(size: 17, weight: FontWeight.w600, height: 1.3),
      titleSmall: body(size: 15, weight: FontWeight.w600, height: 1.3),
      bodyLarge: body(size: 17, weight: FontWeight.w400, height: 1.4),
      bodyMedium: body(size: 15, weight: FontWeight.w400, height: 1.4),
      bodySmall: body(
        size: 13,
        weight: FontWeight.w400,
        color: tokens.muted,
        height: 1.35,
      ),
      labelLarge: body(size: 16, weight: FontWeight.w600, height: 1.25),
      labelMedium: body(size: 13, weight: FontWeight.w600, height: 1.25),
      labelSmall: body(
        size: 12,
        weight: FontWeight.w600,
        color: tokens.muted,
        height: 1.25,
      ),
    );
  }

  static Widget _centerForeground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    return DefaultTextStyle.merge(
      textAlign: TextAlign.center,
      child: child ?? const SizedBox.shrink(),
    );
  }

  static bool _isDark(AppThemeTokens tokens) =>
      ThemeData.estimateBrightnessForColor(tokens.sky) == Brightness.dark;
}
