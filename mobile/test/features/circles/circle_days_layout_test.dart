import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/features/circles/presentation/circle_days_field.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _fullDays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

Future<void> _pump(
  WidgetTester tester, {
  required TextEditingController controller,
  required double width,
  AppThemeId themeId = AppThemeId.sanctuaryDay,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: AppTheme.build(themeId),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CircleDaysField(controller: controller),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<Rect> _dayRects(WidgetTester tester) => [
  for (final day in _fullDays) tester.getRect(find.bySemanticsLabel(day)),
];

void main() {
  testWidgets('seven day toggles share a row at 390 width', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(tester, controller: controller, width: 390);

    final rects = _dayRects(tester);
    expect(rects, hasLength(7));
    for (final rect in rects) {
      expect(rect.width, greaterThanOrEqualTo(44));
      expect(rect.height, greaterThanOrEqualTo(44));
      expect((rect.center.dy - rects.first.center.dy).abs(), lessThan(0.01));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('seven day toggles wrap 4 + 3 at 320 width', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(tester, controller: controller, width: 320);

    final rects = _dayRects(tester);
    expect(rects, hasLength(7));
    final firstRowY = rects.first.center.dy;
    final firstRow = rects
        .where((r) => (r.center.dy - firstRowY).abs() < 0.01)
        .toList();
    final secondRow = rects
        .where((r) => (r.center.dy - firstRowY).abs() >= 0.01)
        .toList();
    expect(firstRow, hasLength(4));
    expect(secondRow, hasLength(3));
    for (final rect in [...firstRow, ...secondRow]) {
      expect(rect.width, moreOrLessEquals(48));
      expect(rect.height, moreOrLessEquals(48));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected day nuqta uses onLantern in sanctuaryNight', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'SUN');
    addTearDown(controller.dispose);

    await _pump(
      tester,
      controller: controller,
      width: 390,
      themeId: AppThemeId.sanctuaryNight,
    );

    final nuqta = tester.widget<Nuqta>(find.byType(Nuqta));
    final tokens = AppTheme.tokensFor(AppThemeId.sanctuaryNight);
    expect(nuqta.color, tokens.onLantern);
  });
}
