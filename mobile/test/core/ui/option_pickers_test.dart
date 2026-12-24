import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/core/ui/iso_options.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    theme: AppTheme.build(AppThemeId.sanctuaryDay),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );
}

void main() {
  testWidgets('IsoCountryDropdown shows picker hint when empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(label: 'Country', value: null, onChanged: (_) {}),
      ),
    );

    expect(find.text('Select'), findsOneWidget);
  });

  testWidgets('IsoCountryDropdown shows the selected country code', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(label: 'Country', value: 'DE', onChanged: (_) {}),
      ),
    );

    expect(find.text('DE'), findsOneWidget);
  });

  testWidgets('IsoCountryDropdown searches and selects a country', (
    tester,
  ) async {
    String? changed;
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(
          label: 'Country',
          value: null,
          onChanged: (value) => changed = value,
        ),
      ),
    );

    await tester.tap(find.byType(EntityPickerField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DE');
    await tester.pump();

    final option = find.descendant(
      of: find.byType(ListView),
      matching: find.text('DE'),
    );
    expect(option, findsOneWidget);
    await tester.tap(option);
    await tester.pumpAndSettle();

    expect(changed, 'DE');
  });

  testWidgets('IsoCountryDropdown clears a selected country', (tester) async {
    var called = false;
    String? changed = 'unset';
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(
          label: 'Country',
          value: 'DE',
          onChanged: (value) {
            called = true;
            changed = value;
          },
        ),
      ),
    );

    await tester.tap(find.byType(EntityPickerField));
    await tester.pumpAndSettle();
    expect(find.text('Clear'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(changed, isNull);
  });

  testWidgets('CanonicalTimeZoneDropdown keeps an unknown zone visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        CanonicalTimeZoneDropdown(
          label: 'Time zone',
          value: 'Mars/Base',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Mars/Base'), findsOneWidget);
  });
}
