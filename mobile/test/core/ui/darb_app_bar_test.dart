import 'dart:io';

import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_app_bar.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void _noop() {}

Widget _homeApp({
  required PreferredSizeWidget detail,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.build(AppThemeId.sanctuaryDay, locale: locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(appBar: detail),
  );
}

void _se320De(WidgetTester tester) {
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

Widget _app({
  required PreferredSizeWidget detail,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.build(AppThemeId.sanctuaryDay, locale: locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    initialRoute: '/detail',
    routes: {
      '/': (_) => const Scaffold(),
      '/detail': (_) => Scaffold(appBar: detail),
    },
  );
}

int _lineCount(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  if (text.isEmpty) return 0;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final roots = <SemanticsNode>[];
  void collect(PipelineOwner owner) {
    final root = owner.semanticsOwner?.rootSemanticsNode;
    if (root != null) roots.add(root);
    owner.visitChildren(collect);
  }

  collect(tester.binding.rootPipelineOwner);
  final out = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    out.add(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  for (final root in roots) {
    walk(root);
  }
  return out;
}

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

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await load('Cormorant', ['assets/fonts/Cormorant-wght.ttf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic-wght.ttf']);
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

void main() {
  setUpAll(_loadFonts);

  testWidgets('short title stays one line in the titleLarge size',
      (tester) async {
    await tester.pumpWidget(
      _app(detail: const DarbAppBar(title: 'Home')),
    );
    await tester.pumpAndSettle();

    final paragraph = tester.renderObject<RenderParagraph>(find.text('Home'));
    final theme = AppTheme.build(AppThemeId.sanctuaryDay);
    expect(paragraph.text.style?.fontSize, theme.textTheme.titleLarge?.fontSize);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(_lineCount(paragraph), 1);
  });

  for (final locale in const [Locale('de'), Locale('ar')]) {
    testWidgets(
        'long German title fits two lines on 320pt at 1.3 scale '
        '${locale.languageCode == 'ar' ? 'in RTL' : 'with a back button'}',
        (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      tester.platformDispatcher
        ..textScaleFactorTestValue = 1.3
        ..localesTestValue = [locale];
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });

      const title = 'Neue Memorisierung erfassen';
      await tester.pumpWidget(
        _app(detail: const DarbAppBar(title: title), locale: locale),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(_lineCount(paragraph), lessThanOrEqualTo(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('title is announced once as a header', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(detail: const DarbAppBar(title: 'Home')),
    );
    await tester.pumpAndSettle();

    final hits = _semanticsNodes(tester)
        .where((node) => '${node.label} ${node.value} ${node.hint}'
            .contains('Home'))
        .toList();
    expect(hits, hasLength(1));
    expect(hits.single.label, 'Home');
    expect(hits.single.getSemanticsData().flagsCollection.isHeader, isTrue);
    handle.dispose();
  });

  testWidgets(
    'German long word stays unbroken in de at 320pt 1.3 with two actions',
    (tester) async {
      _se320De(tester);
      const title = 'Benachrichtigungen';
      await tester.pumpWidget(
        _homeApp(
          locale: const Locale('de'),
          detail: DarbAppBar(
            title: title,
            actions: [
              IconButton(onPressed: _noop, icon: const Icon(Icons.search)),
              IconButton(onPressed: _noop, icon: const Icon(Icons.more_vert)),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsNothing);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
      expect(_lineCount(paragraph), 1);
      expect(paragraph.didExceedMaxLines, isFalse);
      final rect = tester.getRect(find.text(title));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'German long word stays unbroken with a back button plus two actions',
    (tester) async {
      _se320De(tester);
      const title = 'Benachrichtigungen';
      await tester.pumpWidget(
        _app(
          locale: const Locale('de'),
          detail: DarbAppBar(
            title: title,
            actions: [
              IconButton(onPressed: _noop, icon: const Icon(Icons.search)),
              IconButton(onPressed: _noop, icon: const Icon(Icons.more_vert)),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
      expect(_lineCount(paragraph), 1);
      expect(paragraph.didExceedMaxLines, isFalse);
      final rect = tester.getRect(find.text(title));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('two-word title that fits two lines keeps titleMedium', (
    tester,
  ) async {
    _se320De(tester);
    const title = 'Benachrichtigungen verwalten';
    await tester.pumpWidget(
      _app(
        detail: const DarbAppBar(title: title),
        locale: const Locale('de'),
      ),
    );
    await tester.pumpAndSettle();

    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    final theme = AppTheme.build(
      AppThemeId.sanctuaryDay,
      locale: const Locale('de'),
    );
    expect(
      paragraph.text.style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(_lineCount(paragraph), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wrapped FilledButton label resolves to centered text',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 160,
              child: FilledButton(
                onPressed: _noop,
                child: const Text('Anwesenheit aufnehmen'),
              ),
            ),
          ),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Anwesenheit aufnehmen'),
    );
    expect(paragraph.textAlign, TextAlign.center);
    expect(_lineCount(paragraph), greaterThan(1));
  });
}
