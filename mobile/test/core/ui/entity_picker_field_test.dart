import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const options = [
    LookupOption(id: 's1', label: 'Amina'),
    LookupOption(id: 's2', label: 'Yusuf', subtitle: 'Circle A'),
  ];

  testWidgets('EntityPickerField selection calls onChanged', (tester) async {
    LookupOption? changed;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EntityPickerField(
            label: 'Student',
            options: options,
            value: null,
            onChanged: (option) => changed = option,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(EntityPickerField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yusuf'));
    await tester.pumpAndSettle();

    expect(changed?.id, 's2');
    expect(changed?.label, 'Yusuf');
  });

  testWidgets('EntityPickerField shows unknown status and keeps free text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EntityPickerField(
            label: 'Student',
            options: const [
              LookupOption(
                id: 's1',
                label: 'Amina',
                subtitle: 'MYSTERY',
                extra: {'status': 'MYSTERY'},
              ),
              LookupOption(id: 's2', label: 'Yusuf', subtitle: 'Hifz'),
            ],
            value: 's1',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Unknown status'), findsOneWidget);
    expect(find.text('MYSTERY'), findsNothing);

    await tester.tap(find.byType(EntityPickerField));
    await tester.pumpAndSettle();

    expect(find.text('Unknown status'), findsWidgets);
    expect(find.text('Hifz'), findsOneWidget);
    expect(find.text('MYSTERY'), findsNothing);
  });

  testWidgets('EntityPickerField required validation reports empty',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Form(
            key: formKey,
            child: EntityPickerField(
              label: 'Student',
              options: options,
              value: null,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
  });
}
