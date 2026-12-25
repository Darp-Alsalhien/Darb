import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/core/ui/iso_options.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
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

  testWidgets('IsoCountryDropdown shows the selected country name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(label: 'Country', value: 'DE', onChanged: (_) {}),
      ),
    );

    expect(find.text('Germany'), findsOneWidget);
    expect(find.text('DE'), findsNothing);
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
    await tester.enterText(find.byType(TextField), 'Germ');
    await tester.pump();

    final option = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Germany'),
    );
    expect(option, findsOneWidget);
    expect(find.text('DE'), findsNothing);
    await tester.tap(option);
    await tester.pumpAndSettle();

    expect(changed, 'DE');
  });

  testWidgets('IsoCountryDropdown localizes, sorts and filters in German', (
    tester,
  ) async {
    String? changed;
    await tester.pumpWidget(
      _app(
        IsoCountryDropdown(
          label: 'Land',
          value: 'DE',
          onChanged: (value) => changed = value,
        ),
        locale: const Locale('de'),
      ),
    );

    expect(find.text('Deutschland'), findsOneWidget);
    expect(find.text('DE'), findsNothing);

    await tester.tap(find.byType(EntityPickerField));
    await tester.pumpAndSettle();
    expect(find.text('Leeren'), findsOneWidget);

    final egypt = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Ägypten'),
    );
    final albania = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Albanien'),
    );
    expect(egypt, findsOneWidget);
    expect(albania, findsOneWidget);
    expect(
      tester.getTopLeft(egypt).dy,
      lessThan(tester.getTopLeft(albania).dy),
    );

    await tester.scrollUntilVisible(
      find.text('Zypern'),
      600,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Zypern'), findsOneWidget);
    expect(find.text('Ägypten'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Ägyp');
    await tester.pump();
    final filteredEgypt = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Ägypten'),
    );
    expect(filteredEgypt, findsOneWidget);
    await tester.tap(filteredEgypt);
    await tester.pumpAndSettle();

    expect(changed, 'EG');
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
