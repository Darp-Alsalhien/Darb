import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Design tokens for the active UX system.
/// Features depend on this extension, not on a specific palette file.
@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.id,
    required this.sky,
    required this.surface,
    required this.surfaceBorder,
    required this.lantern,
    required this.ink,
    required this.muted,
    required this.fieldFill,
    required this.heroGlow,
    required this.radius,
  });

  final String id;
  final Color sky;
  final Color surface;
  final Color surfaceBorder;
  final Color lantern;
  final Color ink;
  final Color muted;
  final Color fieldFill;
  final Color heroGlow;
  final double radius;

  static AppThemeTokens of(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>();
    assert(tokens != null, 'AppThemeTokens missing — wire via AppTheme.build');
    return tokens!;
  }

  @override
  AppThemeTokens copyWith({
    String? id,
    Color? sky,
    Color? surface,
    Color? surfaceBorder,
    Color? lantern,
    Color? ink,
    Color? muted,
    Color? fieldFill,
    Color? heroGlow,
    double? radius,
  }) {
    return AppThemeTokens(
      id: id ?? this.id,
      sky: sky ?? this.sky,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      lantern: lantern ?? this.lantern,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      fieldFill: fieldFill ?? this.fieldFill,
      heroGlow: heroGlow ?? this.heroGlow,
      radius: radius ?? this.radius,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    return AppThemeTokens(
      id: t < 0.5 ? id : other.id,
      sky: Color.lerp(sky, other.sky, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      lantern: Color.lerp(lantern, other.lantern, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      fieldFill: Color.lerp(fieldFill, other.fieldFill, t)!,
      heroGlow: Color.lerp(heroGlow, other.heroGlow, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
    );
  }
}
