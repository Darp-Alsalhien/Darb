import 'dart:io';

import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/resources/data/catalog_mapper.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_detail_body.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_list_row.dart';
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

String _wrapped(String email) =>
    email.replaceAll('@', '\u200B@').replaceAll('.', '\u200B.');

void _setPhone(WidgetTester tester) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 640);
  tester.platformDispatcher
    ..textScaleFactorTestValue = 1.3
    ..localesTestValue = [const Locale('de')];
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
}

Future<void> _pumpDe(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      theme: AppTheme.build(
        AppThemeId.sanctuaryDay,
        locale: const Locale('de'),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: home)),
    ),
  );
  await tester.pumpAndSettle();
}

int _lineCount(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  if (text.isEmpty) return 0;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

Map<String, dynamic> _student() => {
  'id': 's1',
  'userId': 'us1',
  'fullName': 'Yusuf Rahman',
  'email': _longEmail,
  'mosqueId': 'm1',
  'mosqueName': 'Al-Noor Mosque',
  'status': 'ACTIVE',
  'memorizedJuz': '3',
  'dateOfBirth': '2012-01-14',
  'gender': 'MALE',
  'phone': '+49 151 2345678',
  'guardianEmail': _longEmail,
  'startTime': '16:30:00',
};

void main() {
  setUpAll(_loadFonts);

  testWidgets('student list row wraps a long email in de at 320pt 1.3', (
    tester,
  ) async {
    _setPhone(tester);
    final item = mapCatalogItem(_student());
    await _pumpDe(
      tester,
      CatalogListRow(
        destination: AppDestination.students,
        item: item,
        onTap: () {},
      ),
    );
    expect(tester.takeException(), isNull);

    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      expect(paragraph.didExceedMaxLines, isFalse);
    }
    final finder = find.text(_wrapped(_longEmail));
    expect(finder, findsOneWidget);
    expect(tester.widget<Text>(finder).maxLines, 4);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    final lines = _lineCount(paragraph);
    expect(lines, greaterThan(1));
    expect(lines, lessThanOrEqualTo(4));
  });

  testWidgets(
    'student detail wraps a long email and keeps phone and time on one line',
    (tester) async {
      _setPhone(tester);
      final item = mapCatalogItem(_student());
      await _pumpDe(
        tester,
        Column(
          children: [
            CatalogDetailIdentity(
              destination: AppDestination.students,
              item: item,
            ),
            CatalogFactGroup(
              destination: AppDestination.students,
              item: item,
              valueOf: catalogFieldValue,
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);

      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      final emails = find.text(_wrapped(_longEmail));
      expect(emails, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final finder = emails.at(i);
        expect(tester.widget<Text>(finder).maxLines, 4);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: finder, matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(_lineCount(paragraph), greaterThan(1));
      }

      final phone = find.text('+49 151 2345678');
      expect(phone, findsOneWidget);
      expect(tester.widget<Text>(phone).maxLines, 1);
      expect(_lineCount(tester.renderObject<RenderParagraph>(phone)), 1);

      final time = find.textContaining('16:30');
      expect(time, findsOneWidget);
      expect(tester.widget<Text>(time).maxLines, 1);
      expect(_lineCount(tester.renderObject<RenderParagraph>(time)), 1);

      // A circle row keeps its time range on one line.
      final circle = mapCatalogItem({
        'id': 'c1',
        'name': 'Al-Fajr circle',
        'teacherName': 'Ustadh Kareem Nasser',
        'startTime': '16:30:00',
        'status': 'ACTIVE',
      });
      await _pumpDe(
        tester,
        CatalogListRow(
          destination: AppDestination.circles,
          item: circle,
          onTap: () {},
        ),
      );
      expect(tester.takeException(), isNull);
      final rowTime = find.textContaining('16:30');
      expect(rowTime, findsOneWidget);
      expect(tester.widget<Text>(rowTime).maxLines, 1);
    },
  );
}
