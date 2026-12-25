import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/app/theme/app_theme_tokens.dart';
import 'package:darb_mobile/core/ui/lantern_form.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Widget home,
  double width = 430,
  double textScale = 1.0,
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 900);
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..localesTestValue = [locale];
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.build(AppThemeId.sanctuaryDay, locale: locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Align(alignment: AlignmentDirectional.topStart, child: home),
      ),
    ),
  );
}

InputDecoration _decoration(WidgetTester tester) {
  final field = tester.widget<TextField>(
    find.descendant(
      of: find.byType(LanternField),
      matching: find.byType(TextField),
    ),
  );
  return field.decoration!;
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
  testWidgets('short label stays in labelText with no external label', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      home: LanternField(controller: controller, label: 'Email'),
    );

    expect(_decoration(tester).labelText, 'Email');
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('long label is shown in full above the field, not ellipsised', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const label = 'Verspätungsschwelle Minuten (optional)';
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      width: 320,
      home: Form(
        key: formKey,
        child: LanternField(
          controller: controller,
          label: label,
          obscure: true,
          hint: 'Hint text',
          helper: 'Helper text',
        ),
      ),
    );
    await tester.pump();

    expect(_decoration(tester).labelText, isNull);
    final labelFinder = find.text(label);
    expect(labelFinder, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(labelFinder);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(_lineCount(paragraph), greaterThan(1));
    expect(paragraph.text.style?.fontSize, isNotNull);

    final fieldElement = tester.element(find.byType(LanternField));
    final theme = Theme.of(fieldElement);
    final tokens = AppThemeTokens.of(fieldElement);
    final floatingEffective =
        (theme.textTheme.bodyMedium?.fontSize ?? 14) * 0.75;
    final aboveStyle = paragraph.text.style!;
    expect(aboveStyle.fontSize!, greaterThanOrEqualTo(floatingEffective));
    expect(aboveStyle.fontSize, theme.textTheme.labelSmall?.fontSize);
    expect(aboveStyle.fontWeight, FontWeight.w500);
    expect(aboveStyle.color, tokens.muted);

    final labelRect = tester.getRect(labelFinder);
    final fieldRect = tester.getRect(find.byType(TextFormField));
    expect(fieldRect.top - labelRect.bottom, moreOrLessEquals(8, epsilon: 0.5));
    expect(find.text('Helper text'), findsOneWidget);
    expect(find.text('Hint text'), findsOneWidget);

    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    final l10n = AppLocalizations.of(tester.element(find.byType(LanternField)));
    expect(find.text(l10n.fieldRequired), findsOneWidget);
  });

  testWidgets('long label above is announced once as the label of the field', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const label = 'Verspätungsschwelle Minuten (optional)';
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      width: 320,
      textScale: 1.3,
      home: LanternField(controller: controller, label: label),
    );
    await tester.pump();

    final nodes = <SemanticsNode>[];
    void collect(PipelineOwner owner) {
      final root = owner.semanticsOwner?.rootSemanticsNode;
      if (root != null) nodes.add(root);
      owner.visitChildren(collect);
    }

    collect(tester.binding.rootPipelineOwner);
    final all = <SemanticsNode>[];
    void walk(SemanticsNode node) {
      all.add(node);
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    for (final root in nodes) {
      walk(root);
    }
    final hits = all
        .where((n) => '${n.label} ${n.value} ${n.hint}'.contains(label))
        .toList();
    expect(hits, hasLength(1));
    expect(hits.single.label, label);
    expect(hits.single.getSemanticsData().flagsCollection.isTextField, isTrue);
    handle.dispose();
  });

  testWidgets('label that only fits while resting inline still goes above', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const label = 'Verspätungsschwelle Minuten Zahl';
    await _pump(
      tester,
      width: 430,
      home: LanternField(controller: controller, label: label),
    );

    expect(
      _decoration(tester).floatingLabelBehavior,
      FloatingLabelBehavior.auto,
    );
    expect(_decoration(tester).labelText, isNull);
    expect(find.text(label), findsOneWidget);
  });

  testWidgets('text and focus survive the switch to the label above', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const label = 'Verspätungsschwellen';
    var width = 500.0;
    late StateSetter setState;
    final formKey = GlobalKey<FormState>();

    await _pump(
      tester,
      width: width,
      textScale: 1.3,
      home: StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return SizedBox(
            width: width,
            child: Form(
              key: formKey,
              child: LanternField(
                controller: controller,
                label: label,
                validator: (value) => value == 'x' ? 'Bad value' : null,
              ),
            ),
          );
        },
      ),
    );

    expect(_decoration(tester).labelText, label);
    await tester.enterText(find.byType(TextFormField), 'x');
    await tester.tap(find.byType(TextFormField));
    await tester.pump();
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Bad value'), findsOneWidget);
    final editable = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(LanternField),
        matching: find.byType(EditableText),
      ),
    );
    expect(editable.focusNode.hasFocus, isTrue);

    setState(() => width = 320);
    await tester.pump();

    expect(_decoration(tester).labelText, isNull);
    expect(find.text(label), findsOneWidget);
    expect(controller.text, 'x');
    expect(find.text('Bad value'), findsOneWidget);
    final editableAfter = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(LanternField),
        matching: find.byType(EditableText),
      ),
    );
    expect(editableAfter.focusNode.hasFocus, isTrue);
  });
}
