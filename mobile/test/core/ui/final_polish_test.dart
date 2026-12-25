import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_app_bar.dart';
import 'package:darb_mobile/core/ui/darb_feedback.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/core/ui/lantern_form.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Widget home,
  AppThemeId themeId = AppThemeId.sanctuaryDay,
  Locale locale = const Locale('en'),
  double width = 430,
  double textScale = 1.0,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.build(themeId, locale: locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  );
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
      'DarbMessagePane centres its title at 390 in ${locale.languageCode}',
      (tester) async {
        const title = 'Nothing here yet';
        await _pump(
          tester,
          locale: locale,
          width: 390,
          home: const DarbMessagePane(icon: Icons.inbox_outlined, title: title),
        );

        final center = tester.getCenter(find.text(title));
        expect(center.dx, moreOrLessEquals(390 / 2, epsilon: 1));
      },
    );

    testWidgets('DarbSectionHeader aligns with a field and leaves 16 below in '
        '${locale.languageCode}', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        locale: locale,
        width: 390,
        home: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DarbSectionHeader(title: 'Details'),
              LanternField(controller: controller, label: 'Name'),
            ],
          ),
        ),
      );

      final headerRect = tester.getRect(find.text('Details'));
      final fieldRect = tester.getRect(find.byType(LanternField));
      if (locale.languageCode == 'ar') {
        expect(headerRect.right, moreOrLessEquals(fieldRect.right));
      } else {
        expect(headerRect.left, moreOrLessEquals(fieldRect.left));
      }
      expect(fieldRect.top - headerRect.bottom, greaterThanOrEqualTo(15.9));
    });
  }

  testWidgets('DarbAppBar keeps a long back-button title 16 from the edge', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    const title = 'Anwesenheit bearbeiten und nachtragen';
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        theme: AppTheme.build(
          AppThemeId.sanctuaryDay,
          locale: const Locale('de'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: '/detail',
        routes: {
          '/': (_) => const Scaffold(),
          '/detail': (_) => const Scaffold(appBar: DarbAppBar(title: title)),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsOneWidget);
    final rect = tester.getRect(find.text(title));
    expect(rect.right, lessThanOrEqualTo(320 - 16));
  });

  testWidgets(
    'LanternField phone and email fields keep LTR aligned to reading edge',
    (tester) async {
      final phone = TextEditingController();
      addTearDown(phone.dispose);

      await _pump(
        tester,
        locale: const Locale('ar'),
        home: LanternField(
          controller: phone,
          label: 'Phone',
          keyboardType: TextInputType.phone,
        ),
      );
      var editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(LanternField),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.textAlign, TextAlign.right);

      await _pump(
        tester,
        locale: const Locale('en'),
        home: LanternField(
          controller: phone,
          label: 'Phone',
          keyboardType: TextInputType.phone,
        ),
      );
      editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(LanternField),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.textAlign, TextAlign.left);

      await _pump(
        tester,
        locale: const Locale('ar'),
        home: LanternField(controller: phone, label: 'Name'),
      );
      editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(LanternField),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.textAlign, TextAlign.start);
    },
  );
}
