import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_fields.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({required Widget home, Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.build(AppThemeId.sanctuaryDay, locale: locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );
}

void main() {
  testWidgets('DarbTile title gets more than half the row with a short trailing',
      (tester) async {
    await tester.pumpWidget(
      _app(
        home: const SizedBox(
          width: 320,
          child: DarbTile(
            title: 'A reasonably long student name',
            trailing: StatusPill(label: 'OK', tone: StatusTone.success),
          ),
        ),
      ),
    );

    final titleWidth = tester.getSize(find.text('A reasonably long student name')).width;
    expect(titleWidth, greaterThan(160));
  });

  testWidgets('date and time fields follow external controller changes',
      (tester) async {
    final date = TextEditingController();
    final time = TextEditingController();
    addTearDown(date.dispose);
    addTearDown(time.dispose);
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      _app(
        home: Form(
          key: formKey,
          child: Column(
            children: [
              DarbDateField(controller: date, label: 'Date'),
              DarbTimeField(controller: time, label: 'Time'),
            ],
          ),
        ),
      ),
    );

    date.text = '2026-12-24';
    time.text = '16:30:00';
    await tester.pump();

    expect(find.textContaining('December'), findsOneWidget);
    expect(find.text('16:30'), findsOneWidget);
    expect(time.text, '16:30:00');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('entity picker follows an external value after load',
      (tester) async {
    String? value;
    await tester.pumpWidget(
      _app(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              children: [
                EntityPickerField(
                  label: 'Student',
                  options: const [
                    LookupOption(id: '1', label: 'Amina', subtitle: 'ACTIVE'),
                    LookupOption(id: '2', label: 'Yusuf', subtitle: 'ACTIVE'),
                  ],
                  value: value,
                  onChanged: (option) => setState(() => value = option?.id),
                ),
                TextButton(
                  onPressed: () => setState(() => value = '2'),
                  child: const Text('Load'),
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.text('Yusuf'), findsNothing);
    await tester.tap(find.text('Load'));
    await tester.pump();
    expect(find.text('Yusuf'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
  });

  testWidgets('choice field follows external selected changes', (tester) async {
    var selected = 'PRESENT';
    await tester.pumpWidget(
      _app(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              children: [
                DarbChoiceField<String>(
                  label: 'Status',
                  values: const ['PRESENT', 'LATE'],
                  labelOf: (value) => value,
                  selected: selected,
                  onChanged: (value) => setState(() => selected = value),
                ),
                TextButton(
                  onPressed: () => setState(() => selected = 'LATE'),
                  child: const Text('Load'),
                ),
              ],
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Load'));
    await tester.pump();
    final lateChip = tester.widget<Semantics>(
      find.descendant(
        of: find.byType(DarbChoiceField<String>),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == 'LATE',
        ),
      ),
    );
    expect(lateChip.properties.selected, isTrue);
  });

  testWidgets('unparseable time is not reported as Required', (tester) async {
    final time = TextEditingController(text: 'nope');
    addTearDown(time.dispose);
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _app(
        home: Form(
          key: formKey,
          child: DarbTimeField(
            controller: time,
            label: 'Time',
            requiredField: true,
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsNothing);
    expect(find.text('Enter a time as HH:mm'), findsOneWidget);
    expect(time.text, 'nope');
  });

  testWidgets('iOS date and time pickers use a wheel and keep ISO values',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final date = TextEditingController(text: '2026-12-15');
    final time = TextEditingController(text: '08:30');
    addTearDown(date.dispose);
    addTearDown(time.dispose);

    await tester.pumpWidget(
      _app(
        home: Column(
          children: [
            DarbDateField(
              controller: date,
              label: 'Date',
              firstDate: DateTime(2026, 12, 1),
              lastDate: DateTime(2026, 12, 31),
            ),
            DarbTimeField(controller: time, label: 'Time'),
          ],
        ),
      ),
    );

    await tester.tap(find.byType(DarbDateField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(date.text, '2026-12-15');
    expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date.text), isTrue);

    await tester.tap(find.byType(DarbTimeField));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(time.text, '08:30');
    expect(RegExp(r'^\d{2}:\d{2}$').hasMatch(time.text), isTrue);
  });
}
