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
    required this.sunken,
    required this.outline,
    required this.onLantern,
    required this.gold,
    required this.goldInk,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.danger,
    required this.dangerBg,
    required this.info,
    required this.infoBg,
    required this.heroTop,
    required this.heroBottom,
    required this.onHero,
    required this.heroGold,
    required this.shadow,
    required this.markDisc,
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

  /// Wells, search fields, skeletons, unselected segments.
  final Color sunken;

  /// Input and control outlines (>= 3:1 against adjacent surfaces).
  final Color outline;

  /// Text and icons on [lantern].
  final Color onLantern;

  /// Nuqta and path stroke. Never used as text in Day.
  final Color gold;

  /// Gold-coloured text.
  final Color goldInk;

  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color danger;
  final Color dangerBg;
  final Color info;
  final Color infoBg;

  final Color heroTop;
  final Color heroBottom;
  final Color onHero;
  final Color heroGold;

  /// Soft surface shadow. Transparent when the palette uses no shadow.
  final Color shadow;

  /// Deep teal disc behind the gold mark, readable on day and night skies.
  final Color markDisc;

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
    Color? sunken,
    Color? outline,
    Color? onLantern,
    Color? gold,
    Color? goldInk,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? danger,
    Color? dangerBg,
    Color? info,
    Color? infoBg,
    Color? heroTop,
    Color? heroBottom,
    Color? onHero,
    Color? heroGold,
    Color? shadow,
    Color? markDisc,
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
      sunken: sunken ?? this.sunken,
      outline: outline ?? this.outline,
      onLantern: onLantern ?? this.onLantern,
      gold: gold ?? this.gold,
      goldInk: goldInk ?? this.goldInk,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
      heroTop: heroTop ?? this.heroTop,
      heroBottom: heroBottom ?? this.heroBottom,
      onHero: onHero ?? this.onHero,
      heroGold: heroGold ?? this.heroGold,
      shadow: shadow ?? this.shadow,
      markDisc: markDisc ?? this.markDisc,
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
      sunken: Color.lerp(sunken, other.sunken, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      onLantern: Color.lerp(onLantern, other.onLantern, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldInk: Color.lerp(goldInk, other.goldInk, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      heroTop: Color.lerp(heroTop, other.heroTop, t)!,
      heroBottom: Color.lerp(heroBottom, other.heroBottom, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroGold: Color.lerp(heroGold, other.heroGold, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      markDisc: Color.lerp(markDisc, other.markDisc, t)!,
    );
  }
}
