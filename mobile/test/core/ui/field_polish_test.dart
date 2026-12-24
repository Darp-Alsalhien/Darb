import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/app/theme/app_theme_tokens.dart';
import 'package:darb_mobile/core/ui/darb_fields.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/core/ui/lantern_form.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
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

InputDecoration _fieldDecoration(WidgetTester tester) {
  final field = tester.widget<TextField>(
    find.descendant(
      of: find.byType(LanternField),
      matching: find.byType(TextField),
    ),
  );
  return field.decoration!;
}

Material _chipMaterial(WidgetTester tester, String label) {
  final materials = tester.widgetList<Material>(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(Material),
    ),
  );
  return materials.firstWhere((material) => material.shape is StadiumBorder);
}

void main() {
  testWidgets('empty date and time fields keep label and hint apart',
      (tester) async {
    final date = TextEditingController();
    final time = TextEditingController();
    addTearDown(date.dispose);
    addTearDown(time.dispose);

    await _pump(
      tester,
      home: Column(
        children: [
          DarbDateField(controller: date, label: 'Date'),
          DarbTimeField(controller: time, label: 'Time'),
        ],
      ),
    );

    final cases = <(Type, String, String)>[
      (DarbDateField, 'Date', 'Choose a date'),
      (DarbTimeField, 'Time', 'Choose a time'),
    ];
    for (final (type, label, hint) in cases) {
      final scope = find.byType(type);
      final labelRect = tester.getRect(
        find.descendant(of: scope, matching: find.text(label)),
      );
      final hintRect = tester.getRect(
        find.descendant(of: scope, matching: find.text(hint)),
      );
      expect(labelRect.overlaps(hintRect), isFalse);
    }
  });

  testWidgets('long LanternField helper wraps within three lines at 320',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const helper = 'Use at least eight characters in total.';

    await _pump(
      tester,
      width: 320,
      home: LanternField(
        controller: controller,
        label: 'Password',
        obscure: true,
        helper: helper,
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(helper),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  testWidgets('LanternField floats its label on narrow screens',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(
      tester,
      width: 320,
      home: LanternField(controller: controller, label: 'Email'),
    );

    expect(
      _fieldDecoration(tester).floatingLabelBehavior,
      FloatingLabelBehavior.always,
    );
  });

  testWidgets('LanternField lets its label float normally at 430',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(
      tester,
      width: 430,
      home: LanternField(controller: controller, label: 'Email'),
    );

    expect(
      _fieldDecoration(tester).floatingLabelBehavior,
      FloatingLabelBehavior.auto,
    );
  });

  testWidgets('LanternField aligns labels with hints on multiline fields',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(
      tester,
      width: 430,
      home: LanternField(
        controller: controller,
        label: 'Notes',
        maxLines: 4,
      ),
    );

    expect(_fieldDecoration(tester).alignLabelWithHint, isTrue);
  });

  testWidgets('selected untoned chip uses onLantern for its nuqta in the dark',
      (tester) async {
    await _pump(
      tester,
      themeId: AppThemeId.sanctuaryNight,
      home: DarbChoiceField<String>(
        label: 'Status',
        values: const ['PRESENT', 'LATE'],
        labelOf: (value) => value,
        selected: 'PRESENT',
        onChanged: (_) {},
      ),
    );

    final tokens = AppThemeTokens.of(
      tester.element(find.byType(DarbChoiceField<String>)),
    );
    final nuqta = tester.widget<Nuqta>(
      find.descendant(
        of: find.byType(DarbChoiceField<String>),
        matching: find.byType(Nuqta),
      ),
    );
    expect(nuqta.color, tokens.onLantern);
  });

  testWidgets('selected toned chip is outlined in its tone foreground',
      (tester) async {
    await _pump(
      tester,
      home: DarbChoiceField<String>(
        label: 'Status',
        values: const ['PRESENT', 'LATE'],
        labelOf: (value) => value,
        selected: 'PRESENT',
        toneOf: (value) =>
            value == 'PRESENT' ? StatusTone.success : StatusTone.danger,
        onChanged: (_) {},
      ),
    );

    final tokens = AppThemeTokens.of(
      tester.element(find.byType(DarbChoiceField<String>)),
    );
    final selectedShape =
        _chipMaterial(tester, 'PRESENT').shape! as StadiumBorder;
    expect(
      selectedShape.side,
      BorderSide(color: tokens.success, width: 1.5),
    );

    final unselectedShape =
        _chipMaterial(tester, 'LATE').shape! as StadiumBorder;
    expect(unselectedShape.side, BorderSide.none);
  });
}
