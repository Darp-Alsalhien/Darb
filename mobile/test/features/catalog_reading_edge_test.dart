import 'dart:io';

import 'package:darb_mobile/core/ui/reading_edge_text.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_detail_body.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final files = paths.map(File.new).where((f) => f.existsSync()).toList();
    if (files.isEmpty) return;
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }

  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final roboto = [
    for (final w in ['Regular', 'Medium', 'Bold'])
      '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-$w.ttf',
  ];
  for (final family in const [
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    '.AppleSystemUIFont',
    '.SF UI Text',
    '.SF UI Display',
    'Roboto',
  ]) {
    await load(family, roboto);
  }
}

const _longEmail = 'yusuf-abdurrahman.rahman@moschee-frankfurt.example.org';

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
  setUpAll(_loadFonts);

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

  testWidgets(
    'ReadingEdgeText wraps a long email in RTL, keeps semantics and LTR alignment',
    (tester) async {
      final handle = tester.ensureSemantics();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 800);
      tester.platformDispatcher
        ..textScaleFactorTestValue = 1.3
        ..localesTestValue = [const Locale('ar')];
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });

      await _pump(
        tester,
        const SizedBox(
          width: 180,
          child: ReadingEdgeText(
            _longEmail,
            maxLines: 4,
            style: TextStyle(fontSize: 14),
          ),
        ),
        locale: const Locale('ar'),
      );

      final text = tester.widget<Text>(find.byType(Text));
      expect(text.data, contains('\u200B'));
      expect(text.semanticsLabel, _longEmail);
      expect(find.bySemanticsLabel(_longEmail), findsOneWidget);
      expect(find.bySemanticsLabel(text.data!), findsNothing);

      final paragraph = tester.renderObject<RenderParagraph>(
        find.byType(RichText),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.textDirection, TextDirection.ltr);
      expect(paragraph.textAlign, TextAlign.right);

      final data = text.data!;
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: data.length),
      );
      final rightByLine = <int, double>{};
      for (final box in boxes) {
        final key = box.top.round();
        final right = rightByLine[key];
        if (right == null || box.right > right) rightByLine[key] = box.right;
      }
      expect(rightByLine.length, greaterThan(1));
      expect(rightByLine.length, lessThanOrEqualTo(4));
      for (final right in rightByLine.values) {
        expect(right, closeTo(paragraph.size.width, 1.0));
      }
      handle.dispose();
    },
  );

  testWidgets('ReadingEdgeText keeps a short email on one line', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    await _pump(
      tester,
      const SizedBox(
        width: 180,
        child: ReadingEdgeText(
          'a@b.co',
          maxLines: 4,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );

    final text = tester.widget<Text>(find.byType(Text));
    expect(text.semanticsLabel, 'a@b.co');
    expect(find.bySemanticsLabel('a@b.co'), findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.data!.length),
    );
    expect(boxes.map((box) => box.top.round()).toSet(), hasLength(1));
    handle.dispose();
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
