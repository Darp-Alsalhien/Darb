import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/surah_picker_field.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an optional surah can be chosen and cleared back to No surah', (
    tester,
  ) async {
    int? current;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final l10n = AppLocalizations.of(context);
              return SurahPickerField(
                label: l10n.fieldTargetSurah,
                requiredField: false,
                emptyLabel: l10n.noSurah,
                value: current,
                onChanged: (surah) => setState(() => current = surah),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Nothing chosen: the field says No surah.
    expect(find.text('No surah'), findsOneWidget);
    expect(current, isNull);

    // Choose surah 36 from the searchable list.
    await tester.tap(find.text('No surah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Ya-Sin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('36 · يس / Ya-Sin'));
    await tester.pumpAndSettle();
    expect(current, 36);
    expect(find.text('36 · يس / Ya-Sin'), findsOneWidget);

    // Clear it again with the No surah choice: this used to be impossible.
    await tester.tap(find.text('36 · يس / Ya-Sin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No surah'));
    await tester.pumpAndSettle();
    expect(current, isNull);
    expect(find.text('No surah'), findsOneWidget);
  });
}
