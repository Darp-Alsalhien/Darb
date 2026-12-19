import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/app/theme/app_theme_tokens.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Lantern Night tokens are available on Theme', (tester) async {
    late AppThemeTokens tokens;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.lanternNight),
        home: Builder(
          builder: (context) {
            tokens = AppThemeTokens.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(tokens.id, 'lanternNight');
    expect(tokens.lantern, const Color(0xFFE4A33A));
    expect(tokens.sky, const Color(0xFF0E0F12));
  });

  testWidgets('swapping AppThemeId changes tokens without rebuild API change',
      (tester) async {
    for (final id in AppThemeId.values) {
      late AppThemeTokens tokens;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(id),
          home: Builder(
            builder: (context) {
              tokens = AppThemeTokens.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(tokens.id, isNotEmpty);
    }
  });

  testWidgets('Arabic locale is RTL', (tester) async {
    late TextDirection direction;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            direction = Directionality.of(context);
            final l10n = AppLocalizations.of(context);
            expect(l10n.loginButton, 'تسجيل الدخول');
            return Text(l10n.appTitle);
          },
        ),
      ),
    );
    expect(direction, TextDirection.rtl);
  });
}
