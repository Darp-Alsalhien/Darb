import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/circles/presentation/circle_days.dart';
import 'package:darb_mobile/features/circles/presentation/circle_days_field.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('encodeCircleDays matches the API example string', () {
    expect(encodeCircleDays(['THU', 'SUN', 'TUE']), 'SUN,TUE,THU');
    expect(parseCircleDays('SUN,TUE,THU'), {'SUN', 'TUE', 'THU'});
  });

  testWidgets(
    'day toggles submit the same string as the free-text field',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.build(AppThemeId.sanctuaryDay),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CircleDaysField(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Sunday'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Tuesday'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Thursday'));
      await tester.pump();

      // Today's typed input for those three days is the API example SUN,TUE,THU.
      expect(controller.text, 'SUN,TUE,THU');
    },
  );
}
