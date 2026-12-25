import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Widget home,
  Locale locale = const Locale('de'),
}) async {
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
      locale: locale,
      theme: AppTheme.build(
        AppThemeId.sanctuaryDay,
        locale: locale,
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

  testWidgets('a small trailing dot with a fitting word keeps the badge '
      'inline and the chevron', (tester) async {
    await _pump(
      tester,
      home: const DarbTile(
        leading: DarbIconBadge(icon: Icons.notifications_outlined),
        title: 'Wortzahl',
        trailing: Nuqta(size: 8),
        chevron: true,
        onTap: _noop,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    final badgeRect = tester.getRect(find.byType(DarbIconBadge));
    final titleRect = tester.getRect(find.text('Wortzahl'));
    final dotRect = tester.getRect(find.byType(Nuqta));
    expect(titleRect.left, moreOrLessEquals(badgeRect.right + 12));
    expect(dotRect.left, greaterThan(titleRect.right));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Wortzahl'),
    );
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('a wide trailing that takes the room still moves the badge above',
      (tester) async {
    await _pump(
      tester,
      home: const DarbTile(
        leading: DarbIconBadge(icon: Icons.notifications_outlined),
        title: 'Wortat',
        trailing: SizedBox(width: 200, height: 10),
        chevron: true,
        onTap: _noop,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final badgeRect = tester.getRect(find.byType(DarbIconBadge));
    final titleRect = tester.getRect(find.text('Wortat'));
    final trailingRect = tester.getRect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == 200 && widget.height == 10,
      ),
    );
    expect(titleRect.top - badgeRect.bottom, moreOrLessEquals(8, epsilon: 0.5));
    expect(titleRect.left, moreOrLessEquals(badgeRect.left));
    expect(trailingRect.width, moreOrLessEquals(288 * 0.45, epsilon: 0.1));
    expect(trailingRect.right, moreOrLessEquals(304, epsilon: 0.1));
    expect(trailingRect.top, greaterThan(badgeRect.bottom));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Wortat'),
    );
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('in RTL a fitting trailing dot keeps the badge on the right '
      'and a long word lifts it above on the right', (tester) async {
    await _pump(
      tester,
      locale: const Locale('ar'),
      home: const Column(
        children: [
          DarbTile(
            leading: DarbIconBadge(icon: Icons.notifications_outlined),
            title: 'Wortzahl',
            trailing: Nuqta(size: 8),
            chevron: true,
            onTap: _noop,
          ),
          DarbTile(
            leading: DarbIconBadge(icon: Icons.notifications_outlined),
            title: 'Langewortzahl',
            chevron: true,
            onTap: _noop,
          ),
        ],
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    final inlineBadge = tester.getRect(find.byType(DarbIconBadge).at(0));
    final inlineTitle = tester.getRect(find.text('Wortzahl'));
    expect(inlineBadge.right, moreOrLessEquals(304));
    expect(inlineTitle.right, moreOrLessEquals(inlineBadge.left - 12));

    final liftedBadge = tester.getRect(find.byType(DarbIconBadge).at(1));
    final liftedTitle = tester.getRect(find.text('Langewortzahl'));
    expect(liftedBadge.right, moreOrLessEquals(304));
    expect(liftedTitle.right, moreOrLessEquals(liftedBadge.right));
    expect(
      liftedTitle.top - liftedBadge.bottom,
      moreOrLessEquals(8, epsilon: 0.5),
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Langewortzahl'),
    );
    expect(_lineCount(paragraph), 1);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('renders inside intrinsic width and height', (tester) async {
    await _pump(
      tester,
      home: const IntrinsicWidth(
        child: IntrinsicHeight(
          child: DarbTile(
            leading: DarbIconBadge(icon: Icons.notifications_outlined),
            title: 'Kurz',
            subtitle: 'Untertitel',
            trailing: Nuqta(size: 8),
            chevron: true,
            onTap: _noop,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Kurz'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('a trailing TextButton tap works inline and with the badge above',
      (tester) async {
    var inlineTaps = 0;
    var aboveTaps = 0;
    await _pump(
      tester,
      home: Column(
        children: [
          DarbTile(
            leading: const DarbIconBadge(
              icon: Icons.notifications_outlined,
            ),
            title: 'Kurz',
            trailing: TextButton(
              onPressed: () => inlineTaps++,
              child: const Text('Go'),
            ),
            onTap: _noop,
          ),
          DarbTile(
            leading: const DarbIconBadge(
              icon: Icons.notifications_outlined,
            ),
            title: 'Langewort',
            trailing: TextButton(
              onPressed: () => aboveTaps++,
              child: const Text('Go'),
            ),
            onTap: _noop,
          ),
        ],
      ),
    );

    final secondBadge = tester.getRect(find.byType(DarbIconBadge).at(1));
    final secondTitle = tester.getRect(find.text('Langewort'));
    expect(secondTitle.top, greaterThan(secondBadge.bottom));

    await tester.tap(find.text('Go').at(0));
    await tester.pump();
    expect(inlineTaps, 1);
    expect(aboveTaps, 0);

    await tester.tap(find.text('Go').at(1));
    await tester.pump();
    expect(inlineTaps, 1);
    expect(aboveTaps, 1);
  });
}

void _noop() {}
