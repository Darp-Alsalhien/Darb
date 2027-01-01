import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/treasury/domain/treasure.dart';
import 'package:darb_mobile/features/treasury/presentation/treasure_thumb.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('first paintings are spread over frames without a jump, and '
      'kept afterwards', (tester) async {
    Widget grid() => MaterialApp(
      theme: AppTheme.build(AppThemeId.sanctuaryDay),
      home: SingleChildScrollView(
        child: Wrap(
          children: [
            for (final code in kBadgeCodes) TreasureThumb(code: code, size: 60),
          ],
        ),
      ),
    );
    int painted() => find.byType(RawImage).evaluate().length;

    await tester.pumpWidget(grid());
    expect(painted(), 0);
    final before = tester.getSize(find.byType(Wrap));
    await tester.pump();
    expect(painted(), 2);
    for (var i = 0; i < 12; i++) {
      await tester.pump();
    }
    expect(painted(), kBadgeCodes.length);
    expect(tester.getSize(find.byType(Wrap)), before);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(grid());
    expect(painted(), kBadgeCodes.length, reason: 'cached: at once');
  });
}
