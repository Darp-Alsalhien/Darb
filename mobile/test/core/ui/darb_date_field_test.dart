import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_fields.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'DarbDateField stores YYYY-MM-DD with Western digits in Arabic',
    (tester) async {
      final controller = TextEditingController(text: '2026-12-15');
      addTearDown(controller.dispose);
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: AppTheme.build(
            AppThemeId.sanctuaryDay,
            locale: const Locale('ar'),
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Form(
              key: formKey,
              child: DarbDateField(
                controller: controller,
                label: 'تاريخ الجلسة',
                firstDate: DateTime(2026, 12, 1),
                lastDate: DateTime(2026, 12, 31),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DarbDateField));
      await tester.pumpAndSettle();

      await tester.tap(find.text('24'));
      await tester.pumpAndSettle();

      final material = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      );
      await tester.tap(find.text(material.okButtonLabel));
      await tester.pumpAndSettle();

      expect(controller.text, '2026-12-24');
      expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(controller.text), isTrue);
      expect(controller.text.contains(RegExp(r'[٠-٩]')), isFalse);
      expect(formKey.currentState!.validate(), isTrue);
    },
  );
}
