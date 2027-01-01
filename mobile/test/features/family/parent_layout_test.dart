import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_family.dart';
import 'open_family.dart';

/// Name, width, dark, text scale.
const _variants = [
  ('390-light', 390.0, false, 1.0),
  ('390-dark', 390.0, true, 1.0),
  ('320-light', 320.0, false, 1.0),
  ('320-dark-x16', 320.0, true, 1.6),
];

const _screens = [
  ('home1', 1, '/home'),
  ('home3', 3, '/home'),
  ('home0', 0, '/home'),
  ('child', 3, '/family/s1'),
  ('encourage', 1, '/home'),
  ('excuse', 1, '/home'),
];

void main() {
  setUpAll(loadFonts);

  for (final (screen, children, path) in _screens) {
    final sheet = screen == 'encourage' || screen == 'excuse';
    for (final locale in ['en', 'ar', 'de']) {
      for (final (variant, width, dark, scale) in _variants) {
        testWidgets('$screen $locale $variant has no overflow', (tester) async {
          await openFamily(
            tester,
            path,
            api: FakeFamily(children: children),
            locale: locale,
            size: Size(width, sheet ? 700 : 844),
            textScale: scale,
            dark: dark,
          );
          if (sheet) {
            final button = screen == 'encourage'
                ? find.byIcon(Icons.favorite_outline)
                : find.text(
                    lookupAppLocalizations(Locale(locale)).familyExcuseTitle,
                  );
            await tester.ensureVisible(button.first);
            await tester.pump();
            await tester.tap(button.first);
            await settle(tester);
          } else {
            // Tall enough to show the whole page in one picture.
            var extent = 0.0;
            for (final state in tester.stateList<ScrollableState>(
              find.byType(Scrollable),
            )) {
              if (state.position.axis == Axis.vertical &&
                  state.position.maxScrollExtent > extent) {
                extent = state.position.maxScrollExtent;
              }
            }
            tester.view.physicalSize = Size(width, 844 + extent);
            await settle(tester);
          }
          await save(tester, '$screen-$locale-$variant');
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
          await getIt.reset(dispose: false);
        });
      }
    }
  }
}
