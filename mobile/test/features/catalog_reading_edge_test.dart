import 'package:darb_mobile/core/ui/reading_edge_text.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_detail_body.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget home, {Locale? locale}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  );
}

void main() {
  test('looksLatinOnly detects Latin-only text', () {
    expect(looksLatinOnly('Yusuf Rahman'), isTrue);
    expect(looksLatinOnly('عبد الرحمن'), isFalse);
    expect(looksLatinOnly('Al-Fajr حلقة'), isFalse);
    expect(looksLatinOnly('2026'), isFalse);
  });

  test('looksNumericToken detects numeric tokens', () {
    expect(looksNumericToken('16:30'), isTrue);
    expect(looksNumericToken('2026-12-20'), isTrue);
    expect(looksNumericToken('\u206616:30\u2069'), isTrue);
    expect(looksNumericToken('Surah 67'), isFalse);
    expect(looksNumericToken(''), isFalse);
  });

  testWidgets('ReadingEdgeText under Arabic aligns Latin text to reading edge', (
    tester,
  ) async {
    await _pump(
      tester,
      const ReadingEdgeText('Yusuf Rahman'),
      locale: const Locale('ar'),
    );
    final latin = tester.widget<Text>(find.byType(Text));
    expect(latin.textDirection, TextDirection.ltr);
    expect(latin.textAlign, TextAlign.right);

    await _pump(
      tester,
      const ReadingEdgeText('عبد الرحمن'),
      locale: const Locale('ar'),
    );
    final arabic = tester.widget<Text>(find.byType(Text));
    expect(arabic.textDirection, TextDirection.rtl);
    expect(arabic.textAlign, TextAlign.right);
  });

  testWidgets('ReadingEdgeText under English aligns Latin text left', (
    tester,
  ) async {
    await _pump(
      tester,
      const ReadingEdgeText('Yusuf Rahman'),
      locale: const Locale('en'),
    );
    final latin = tester.widget<Text>(find.byType(Text));
    expect(latin.textAlign, TextAlign.left);
  });

  test('catalog fields have no parenthesized labels in en, ar and de', () {
    for (final code in ['en', 'ar', 'de']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final key in ['scheduledStart', 'capacity']) {
        final label = catalogFieldLabel(l10n, key);
        expect(label.contains('('), isFalse, reason: '$code $key: $label');
      }
    }
  });
}
