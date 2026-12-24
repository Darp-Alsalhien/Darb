import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, {required Widget home}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 900);
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      theme: AppTheme.build(
        AppThemeId.sanctuaryDay,
        locale: const Locale('de'),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: 320, child: home),
        ),
      ),
    ),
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

void main() {
  testWidgets('a word that fits keeps the chevron and single line', (
    tester,
  ) async {
    await _pump(
      tester,
      home: const DarbTile(
        leading: DarbIconBadge(icon: Icons.notifications_outlined),
        title: 'Kurz',
        chevron: true,
        onTap: _noop,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(find.text('Kurz'));
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('a word that only fits without the chevron drops it and keeps '
      'the title aligned with its neighbours', (tester) async {
    await _pump(
      tester,
      home: const Column(
        children: [
          DarbTile(
            leading: DarbIconBadge(icon: Icons.notifications_outlined),
            title: 'Kurz',
            chevron: true,
            onTap: _noop,
          ),
          DarbTile(
            leading: DarbIconBadge(icon: Icons.notifications_outlined),
            title: 'Wortzahlwort',
            chevron: true,
            onTap: _noop,
          ),
        ],
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    final shortLeft = tester.getRect(find.text('Kurz')).left;
    final longRect = tester.getRect(find.text('Wortzahlwort'));
    expect(longRect.left, moreOrLessEquals(shortLeft));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Wortzahlwort'),
    );
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('a word that still does not fit moves the leading badge above', (
    tester,
  ) async {
    await _pump(
      tester,
      home: const DarbTile(
        leading: DarbIconBadge(icon: Icons.notifications_outlined),
        title: 'Langewortzahl',
        chevron: true,
        onTap: _noop,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final titleRect = tester.getRect(find.text('Langewortzahl'));
    final badgeRect = tester.getRect(find.byType(DarbIconBadge));
    expect(titleRect.top - badgeRect.bottom, moreOrLessEquals(8, epsilon: 0.5));
    expect(titleRect.left, moreOrLessEquals(badgeRect.left));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Langewortzahl'),
    );
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('trailing is treated as its 45 percent cap when deciding', (
    tester,
  ) async {
    await _pump(
      tester,
      home: const DarbTile(
        leading: DarbIconBadge(icon: Icons.notifications_outlined),
        title: 'Worte',
        trailing: SizedBox(width: 1),
        chevron: true,
        onTap: _noop,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final badgeRect = tester.getRect(find.byType(DarbIconBadge));
    final titleRect = tester.getRect(find.text('Worte'));
    expect(titleRect.left, greaterThan(badgeRect.right));
    expect(titleRect.top, moreOrLessEquals(badgeRect.top, epsilon: 8));
    final paragraph = tester.renderObject<RenderParagraph>(find.text('Worte'));
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });
}

void _noop() {}
