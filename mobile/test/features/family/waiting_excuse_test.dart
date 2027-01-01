import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/features/family/presentation/parent_home.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_family.dart';
import 'open_family.dart';

/// Every child's session a1 (29 December) is excused by the family and not
/// confirmed by staff yet: EXCUSED with excuseSelfSubmitted.
FakeFamily _waitingApi({int children = 2}) =>
    FakeFamily(children: children, excused: const ['a1']);

/// The row of one child: its name and the fixed part of its sentence.
Finder _row(String name, String sentence) => find.byWidgetPredicate(
  (w) => w is Text && (w.data ?? '').contains(name) && (w.data ?? '').contains(sentence),
  description: 'waiting row of $name',
);

/// The last words of the sentence in each language.
const _tail = {
  'en': 'waiting for the teacher.',
  'de': 'wartet auf die Lehrkraft.',
  'ar': 'بانتظار تأكيد المعلم.',
};

void main() {
  setUpAll(loadFonts);
  tearDown(() => getIt.reset(dispose: false));

  testWidgets('each child with a waiting excuse shows name and date, no '
      'second excuse', (tester) async {
    await openFamily(tester, '/home', api: _waitingApi());
    expect(find.text('Worth your attention'), findsOneWidget);
    expect(find.byType(ChildCard), findsNWidgets(2));
    expect(
      find.text('Maryam Al-Hashimi, Dec 29: excuse sent, waiting for the teacher.'),
      findsOneWidget,
    );
    expect(
      find.text('Lukas Bergmann, Dec 29: excuse sent, waiting for the teacher.'),
      findsOneWidget,
    );
    expect(find.text('Send a reason'), findsNothing);
    expect(find.text('See the week'), findsNWidgets(2));
  });

  testWidgets('tapping the waiting excuse opens the child page', (
    tester,
  ) async {
    await openFamily(tester, '/home', api: _waitingApi(children: 1));
    await tester.tap(find.text('See the week'));
    await settle(tester);
    expect(find.text('Maryam Al-Hashimi\'s place'), findsOneWidget);
  });

  for (final locale in ['en', 'ar', 'de']) {
    testWidgets('both waiting excuses fit 320 wide at text scale 1.6 ($locale)', (
      tester,
    ) async {
      await openFamily(
        tester,
        '/home',
        api: _waitingApi(),
        locale: locale,
        size: const Size(320, 844),
        textScale: 1.6,
      );
      final l10n = lookupAppLocalizations(Locale(locale));
      expect(find.text(l10n.familyAttentionTitle), findsOneWidget);
      expect(_row('Maryam Al-Hashimi', _tail[locale]!), findsOneWidget);
      expect(_row('Lukas Bergmann', _tail[locale]!), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('picture of the waiting excuses ($locale)', (tester) async {
      await openFamily(
        tester,
        '/home',
        api: _waitingApi(),
        locale: locale,
        size: const Size(390, 844),
      );
      var extent = 0.0;
      for (final state in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        if (state.position.axis == Axis.vertical &&
            state.position.maxScrollExtent > extent) {
          extent = state.position.maxScrollExtent;
        }
      }
      tester.view.physicalSize = Size(390, 844 + extent);
      await settle(tester);
      await save(tester, 't21-waiting-$locale-390');
      expect(tester.takeException(), isNull);
    });
  }
}
