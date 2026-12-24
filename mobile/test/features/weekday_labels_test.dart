import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/circles/presentation/circle_days_field.dart';
import 'package:darb_mobile/features/resources/domain/entities/catalog_item.dart';
import 'package:darb_mobile/features/resources/presentation/catalog_list_row.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<AppLocalizations> _pumpLocale(
  WidgetTester tester,
  String code,
  Widget home,
) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(code),
      theme: AppTheme.build(AppThemeId.sanctuaryDay),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return home;
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return l10n;
}

void main() {
  testWidgets('weekday lists follow the locale weekday names', (tester) async {
    final ar = await _pumpLocale(tester, 'ar', const SizedBox.shrink());
    expect(formatDaysOfWeek(ar, 'MON,WED'), 'الاثنين، الأربعاء');

    final en = await _pumpLocale(tester, 'en', const SizedBox.shrink());
    expect(formatDaysOfWeek(en, 'MON,WED'), 'Mon, Wed');

    final de = await _pumpLocale(tester, 'de', const SizedBox.shrink());
    expect(formatDaysOfWeek(de, 'MON,WED'), 'Mo, Mi');
  });

  testWidgets('Arabic day toggles show one letter with full-name semantics', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pumpLocale(
      tester,
      'ar',
      CircleDaysField(controller: controller),
    );

    expect(find.text('ح'), findsOneWidget);
    expect(find.bySemanticsLabel('الأحد'), findsOneWidget);
    expect(find.text('الأحد'), findsNothing);
  });

  testWidgets('list rows never show raw withdrawn or unknown status', (
    tester,
  ) async {
    CatalogItem rowItem(String status) => CatalogItem(
      id: 'e1',
      title: 'سارة',
      fields: {'studentName': 'سارة', 'status': status},
    );

    await _pumpLocale(
      tester,
      'ar',
      CatalogListRow(
        destination: AppDestination.enrollments,
        item: rowItem('WITHDRAWN'),
        onTap: () {},
      ),
    );
    expect(find.text('منسحب'), findsOneWidget);
    expect(find.textContaining('WITHDRAWN'), findsNothing);
    expect(find.textContaining('Withdrawn'), findsNothing);

    await _pumpLocale(
      tester,
      'ar',
      CatalogListRow(
        destination: AppDestination.enrollments,
        item: rowItem('FOO_BAR'),
        onTap: () {},
      ),
    );
    expect(find.text('حالة غير معروفة'), findsOneWidget);
    expect(find.textContaining('FOO_BAR'), findsNothing);
    expect(find.textContaining('Unknown status'), findsNothing);
  });
}
