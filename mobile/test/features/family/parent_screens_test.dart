import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/features/family/presentation/parent_home.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/celebration_dialog.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/ceremony.dart';
import 'package:darb_mobile/features/treasury/presentation/unlock_ceremony.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_family.dart';
import 'open_family.dart';

Finder _text(String text) => find.textContaining(text, findRichText: true);

void main() {
  tearDown(() => getIt.reset(dispose: false));

  testWidgets('home with one child', (tester) async {
    await openFamily(tester, '/home');
    expect(find.byType(ChildCard), findsOneWidget);
    expect(find.text('12 of 30 juz'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('Worth your attention'), findsOneWidget);
    expect(_text('was away on Dec 29'), findsOneWidget);
    expect(_text('No session attended'), findsNothing);
    expect(_text('is due on'), findsNothing);
    expect(find.text('Encourage Maryam Al-Hashimi'), findsOneWidget);
  });

  testWidgets('several children and each kind of attention', (tester) async {
    await openFamily(tester, '/home', api: FakeFamily(children: 3));
    expect(find.byType(ChildCard), findsNWidgets(3));
    expect(_text('was away on'), findsOneWidget);
    expect(_text('No session attended by Lukas Bergmann'), findsOneWidget);
    expect(_text('is due on Jan 4'), findsOneWidget);
    for (final name in FakeFamily.names) {
      expect(_text('Encourage $name'), findsOneWidget);
    }
  });

  testWidgets('without a child it explains the invite code', (tester) async {
    await openFamily(tester, '/home', api: FakeFamily(children: 0));
    expect(find.text('No child linked yet'), findsOneWidget);
    expect(find.byType(ChildCard), findsNothing);
    expect(find.text('Worth your attention'), findsNothing);
    await tester.tap(find.text('Enter invite code'));
    await settle(tester);
    expect(find.text('No child linked yet'), findsNothing);
    expect(_text('nvite code'), findsWidgets);
  });

  testWidgets('one failed section leaves the rest and can be retried', (
    tester,
  ) async {
    final api = FakeFamily()..failing.add('goals/');
    await openFamily(tester, '/family/s1', api: api);
    expect(find.text('Could not load'), findsOneWidget);
    expect(find.text('Latest recitations'), findsOneWidget);
    expect(find.text('Maryam Al-Hashimi\'s badges'), findsOneWidget);
    expect(find.text('Surah Al-Mulk, ayat 1–12'), findsOneWidget);
    api.failing.clear();
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text('Could not load'), findsNothing);
    expect(find.text('Surah Al-Mulk'), findsOneWidget);
  });

  testWidgets('a failed check is named on the home page', (tester) async {
    final api = FakeFamily()..failing.add('journey/student');
    await openFamily(tester, '/home', api: api);
    expect(_text('This week could not be loaded'), findsOneWidget);
    expect(_text('Could not check everything'), findsOneWidget);
    expect(find.text('12 of 30 juz'), findsOneWidget);
  });

  testWidgets('child page: third person, waiting state, no celebration and '
      'no last-seen write', (tester) async {
    await openFamily(tester, '/family/s1', api: FakeFamily(children: 3));
    expect(find.text('Waiting for the teacher'), findsOneWidget);
    expect(find.text('Maryam Al-Hashimi\'s place'), findsOneWidget);
    expect(_text('Your place'), findsNothing);
    expect(find.text('This week in the circle'), findsOneWidget);
    expect(_text('your circle'), findsNothing);
    expect(_text('(you)'), findsNothing);
    expect(_text('Your badges'), findsNothing);
    expect(find.text('Aaliyah S.'), findsOneWidget);
    expect(find.byType(CelebrationDialog), findsNothing);
    expect(find.byType(LightingCeremony), findsNothing);
    expect(find.byType(UnlockCeremony), findsNothing);
    final stored = await const FlutterSecureStorage().readAll();
    expect(stored.keys.where((k) => k.contains('journey_seen')), isEmpty);
  });

  testWidgets('nothing is requested about a child who is not linked', (
    tester,
  ) async {
    final api = await openFamily(tester, '/family/other');
    expect(find.text('This page is not available'), findsOneWidget);
    expect(api.requests.where((r) => r.path.contains('other')), isEmpty);
  });

  testWidgets('a kind word: failure keeps the choice, then it is sent', (
    tester,
  ) async {
    final api = FakeFamily()..sending = Sending.fail;
    await openFamily(tester, '/home', api: api);
    await tester.tap(find.text('Encourage Maryam Al-Hashimi'));
    await settle(tester);
    await tester.tap(find.text('Well done'));
    await tester.pump();
    await tester.tap(find.text('Send'));
    await settle(tester);
    expect(_text('Your choice is kept'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    api.sending = Sending.ok;
    await tester.tap(find.text('Send'));
    await settle(tester);
    expect(find.text('Sent to Maryam Al-Hashimi'), findsOneWidget);
    expect(api.requests.lastWhere((r) => r.method == 'POST').body, {
      'studentId': 's1',
      'code': 'WELL_DONE',
    });
  });

  testWidgets('the daily limit is explained kindly', (tester) async {
    await openFamily(
      tester,
      '/home',
      api: FakeFamily()..sending = Sending.limit,
    );
    await tester.tap(find.text('Encourage Maryam Al-Hashimi'));
    await settle(tester);
    await tester.tap(find.text('Keep going'));
    await tester.pump();
    await tester.tap(find.text('Send'));
    await settle(tester);
    expect(find.text('That is all for today'), findsOneWidget);
    expect(_text('5 kind words per child each day'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('That is all for today'), findsNothing);
  });

  testWidgets('an absence is excused with a reason', (tester) async {
    final api = await openFamily(tester, '/home');
    await tester.tap(find.text('Send a reason'));
    await settle(tester);
    await tester.tap(find.text('Travel'));
    await tester.pump();
    await tester.tap(find.text('Submit excuse'));
    await settle(tester);
    final post = api.requests.singleWhere((r) => r.method == 'POST');
    expect(post.path, 'attendance/a1/excuse');
    expect(post.body, containsPair('absenceReason', 'TRAVEL'));
    expect(_text('was away on'), findsNothing);
  });

  testWidgets('parent tabs lead to home, attendance, recitations, messages', (
    tester,
  ) async {
    final api = await openFamily(tester, '/home');
    for (final tab in ['Attendance', 'Messages', 'Home']) {
      await tester.tap(find.bySemanticsLabel(tab).last);
      await settle(tester);
    }
    expect(api.requests.where((r) => r.path == 'students'), isEmpty);
    expect(
      api.requests.where((r) => r.path.startsWith('attendance/circle')),
      isEmpty,
    );
    expect(find.byType(ChildCard), findsOneWidget);
  });
}
