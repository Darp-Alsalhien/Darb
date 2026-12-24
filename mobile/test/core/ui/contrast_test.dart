import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/app/theme/app_theme_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectPairs(AppThemeTokens tokens) {
  final pairs = <(Color, Color)>[
    (tokens.ink, tokens.sky),
    (tokens.ink, tokens.surface),
    (tokens.muted, tokens.sky),
    (tokens.muted, tokens.surface),
    (tokens.onLantern, tokens.lantern),
    (tokens.goldInk, tokens.sky),
    (tokens.goldInk, tokens.surface),
    (tokens.success, tokens.successBg),
    (tokens.warning, tokens.warningBg),
    (tokens.danger, tokens.dangerBg),
    (tokens.info, tokens.infoBg),
    (tokens.onHero, tokens.heroTop),
    (tokens.onHero, tokens.heroBottom),
    (tokens.heroGold, tokens.heroTop),
  ];
  for (final pair in pairs) {
    expect(
      _contrast(pair.$1, pair.$2),
      greaterThanOrEqualTo(4.5),
      reason: '${tokens.id} ${pair.$1} on ${pair.$2}',
    );
  }
}

void main() {
  test('Sanctuary Day text pairs meet 4.5:1', () {
    _expectPairs(AppTheme.tokensFor(AppThemeId.sanctuaryDay));
  });

  test('Sanctuary Night text pairs meet 4.5:1', () {
    _expectPairs(AppTheme.tokensFor(AppThemeId.sanctuaryNight));
  });
}
