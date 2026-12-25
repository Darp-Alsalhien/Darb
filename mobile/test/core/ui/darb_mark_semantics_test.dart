import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('DarbMark is excluded from semantics by default', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        home: const Scaffold(
          body: Column(
            children: [
              DarbMark(size: 56),
              Text('Visible neighbour'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(DarbMark), findsOneWidget);
    expect(find.byType(ExcludeSemantics), findsWidgets);
    expect(find.bySemanticsLabel('Visible neighbour'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(DarbMark)).label,
      isNot(contains('Darb')),
    );
    handle.dispose();
  });

  testWidgets('NuqtaPath exposes one semantic value', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(AppThemeId.sanctuaryDay),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SizedBox(
            width: 280,
            child: NuqtaPath(
              total: 8,
              filled: 3,
              semanticsLabel: '3 of 8',
            ),
          ),
        ),
      ),
    );

    final node = tester.getSemantics(find.byType(NuqtaPath));
    expect(node.label, '3 of 8');
    expect(node.value, '3 / 8');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });
}
