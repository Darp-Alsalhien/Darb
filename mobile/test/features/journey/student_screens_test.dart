import 'package:darb_mobile/app/app.dart';
import 'package:darb_mobile/app/di.dart';
import 'package:darb_mobile/core/network/api_client.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/celebration_dialog.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/ceremony.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/journey_cards.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/living_path_view.dart';
import 'package:darb_mobile/features/treasury/presentation/unlock_ceremony.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../visual/fake_api.dart';

/// The real app as a signed-in student, in English, on a tall phone so lists
/// are built in full.
Future<FakeApi> _open(
  WidgetTester tester,
  String path, {
  FakeStudent student = FakeStudent.active,
  int juz = 12,
  String? seen,
  bool selfLogged = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 5000);
  tester.platformDispatcher.localesTestValue = [const Locale('en')];
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  FlutterSecureStorage.setMockInitialValues({
    'darb.locale': 'en',
    'darb.access_token': 'a',
    'darb.refresh_token': 'r',
    'darb.auth_session':
        '{"accessToken":"a","refreshToken":"r","tokenType":"Bearer",'
        '"expiresIn":3600,"userId":"us1","fullName":"Yusuf Rahman",'
        '"role":"STUDENT","email":"yusuf@example.org"}',
    'darb.journey_seen.s1': ?seen,
  });
  await configureDependencies();
  final api = FakeApi(
    role: 'STUDENT',
    student: student,
    juz: juz,
    selfLogged: selfLogged,
  );
  getIt<ApiClient>().dio.httpClientAdapter = api;
  await tester.pumpWidget(const DarbApp());
  await _settle(tester);
  GoRouter.of(tester.element(find.byType(Navigator).last)).go(path);
  await _settle(tester);
  return api;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 24; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  tearDown(() => getIt.reset(dispose: false));

  testWidgets('home of a student with progress', (tester) async {
    await _open(tester, '/home');
    expect(find.text('12 of 30 juz'), findsOneWidget);
    expect(find.text('Finish Surah Ya-Sin'), findsOneWidget);
    expect(find.text('Session streak'), findsOneWidget);
    expect(find.text('This week in your circle'), findsOneWidget);
    expect(find.text('I am proud of you'), findsOneWidget);
    expect(find.byType(BadgeRow), findsNWidgets(3));
    expect(find.byType(CelebrationDialog), findsNothing);
  });

  testWidgets('home of a new student', (tester) async {
    await _open(tester, '/home', student: FakeStudent.fresh);
    expect(find.text('0 of 30 juz'), findsOneWidget);
    expect(find.text('Log your next recitation'), findsOneWidget);
    expect(find.textContaining('Earn your first points'), findsOneWidget);
    expect(find.text('Your first badge'), findsOneWidget);
    expect(find.text('A message for you'), findsNothing);
  });

  testWidgets('home of a student without a circle', (tester) async {
    await _open(tester, '/home', student: FakeStudent.noCircle);
    expect(find.text('You are not in a circle yet'), findsOneWidget);
    expect(find.byType(RankingCard), findsNothing);
  });

  testWidgets('ranking shows the top three and my own place', (tester) async {
    await _open(tester, '/journey');
    final card = find.byType(RankingCard);
    Finder inCard(String text) =>
        find.descendant(of: card, matching: find.text(text));
    expect(inCard('Aaliyah S.'), findsOneWidget);
    expect(inCard('Bilal O.'), findsOneWidget);
    expect(inCard('Your place'), findsOneWidget);
    expect(inCard('4'), findsOneWidget);
    expect(inCard('280 of 360 points together'), findsOneWidget);
  });

  testWidgets('choosing a world saves it', (tester) async {
    final api = await _open(tester, '/journey');
    await tester.tap(find.text('Sea of Light'));
    await _settle(tester);
    final put = api.requests.where((r) => r.method == 'PUT').single;
    expect(put.path, '/api/v1/journey/me/world');
    expect(put.body, {'world': 'SEA'});
    expect(find.bySemanticsLabel(RegExp('^Sea of Light')), findsOneWidget);
  });

  testWidgets('a student logs a recitation without a grade', (tester) async {
    final api = await _open(tester, '/progress/new');
    expect(find.textContaining('Grade'), findsNothing);
    expect(find.textContaining('Tajweed'), findsNothing);
    // The surah is picked from the searchable list: surah 36, Ya-Sin.
    await tester.tap(find.bySemanticsLabel('Surah number'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Ya-Sin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('36 · يس / Ya-Sin'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(fields.evaluate().length - 2), '1');
    await tester.enterText(fields.at(fields.evaluate().length - 1), '12');
    await tester.tap(find.text('Save session'));
    await _settle(tester);
    final post = api.requests.where((r) => r.method == 'POST').single;
    expect(post.path, '/api/v1/memorization/me');
    expect((post.body as Map).keys, isNot(contains('grade')));
    expect((post.body as Map)['teacherId'], 't1');
  });

  testWidgets('an ungraded self-logged recitation waits for the teacher', (
    tester,
  ) async {
    await _open(tester, '/dashboard', selfLogged: true);
    expect(find.textContaining('Waiting for your teacher'), findsOneWidget);
  });

  testWidgets('celebrates an increase once', (tester) async {
    await _open(
      tester,
      '/home',
      seen:
          '{"juz":11,"level":4,"badges":["FIRST_RECITATION","RECITATIONS_25",'
          '"STREAK_7","EXCELLENT_10","JUZ_1","JUZ_5","PERFECT_WEEK"]}',
    );
    expect(find.byType(LightingCeremony), findsOneWidget);
    await _settle(tester);
    expect(find.byType(LightingCeremony), findsNothing, reason: 'over in 4 s');
    expect(find.byType(UnlockCeremony), findsOneWidget, reason: 'JUZ_10');
    expect(find.byType(CelebrationDialog), findsNothing);
    await _settle(tester);
    await _settle(tester);
    expect(find.byType(UnlockCeremony), findsNothing, reason: 'over in 4 s');
    expect(find.byType(CelebrationDialog), findsOneWidget);
    expect(find.text('You reached 12 juz'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await _settle(tester);
    final stored = await const FlutterSecureStorage().read(
      key: 'darb.journey_seen.s1',
    );
    expect(stored, contains('"juz":12'));
    GoRouter.of(tester.element(find.byType(Navigator).last)).go('/journey');
    await _settle(tester);
    expect(find.byType(CelebrationDialog), findsNothing);
  });

  testWidgets('the ceremony can be skipped with a tap', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _openCeremony(tester);
    expect(find.byType(LightingCeremony), findsOneWidget);
    await tester.tap(find.text('Tap to continue'));
    await _settle(tester);
    expect(find.byType(LightingCeremony), findsNothing);
  });
}

Future<void> _openCeremony(WidgetTester tester) async {
  await _open(tester, '/home');
  tester.view.physicalSize = const Size(390, 844);
  await tester.pump();
  showLightingCeremony(
    tester.element(find.byType(Scaffold).first),
    juz: 13,
    world: PathWorld.stars,
    streak: 3,
  ).ignore();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}
