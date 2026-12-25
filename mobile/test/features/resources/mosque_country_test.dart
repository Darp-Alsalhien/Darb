import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/resources/data/catalog_mapper.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_detail_body.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_list_row.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpDe(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      theme: AppTheme.build(AppThemeId.sanctuaryDay),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: home)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mosque list row shows the country name, not the code', (
    tester,
  ) async {
    final item = mapCatalogItem({
      'id': 'm1',
      'name': 'Al-Noor Mosque',
      'city': 'Frankfurt',
      'country': 'DE',
      'status': 'ACTIVE',
    });
    await _pumpDe(
      tester,
      CatalogListRow(
        destination: AppDestination.mosques,
        item: item,
        onTap: () {},
      ),
    );

    expect(find.text('Frankfurt · Deutschland'), findsOneWidget);
    expect(find.text('DE'), findsNothing);
  });

  testWidgets('mosque detail shows the country name and keeps city once', (
    tester,
  ) async {
    for (final key in ['country', 'addressCountry']) {
      final item = mapCatalogItem({
        'id': 'm1',
        'name': 'Al-Noor Mosque',
        'city': 'Frankfurt',
        key: 'DE',
        'status': 'ACTIVE',
      });
      await _pumpDe(
        tester,
        Column(
          children: [
            CatalogDetailIdentity(
              destination: AppDestination.mosques,
              item: item,
            ),
            CatalogFactGroup(
              destination: AppDestination.mosques,
              item: item,
              valueOf: catalogFieldValue,
            ),
          ],
        ),
      );

      expect(find.text('Deutschland'), findsOneWidget, reason: key);
      expect(find.text('DE'), findsNothing, reason: key);
      expect(find.text('Frankfurt'), findsOneWidget, reason: key);
    }
  });
}
