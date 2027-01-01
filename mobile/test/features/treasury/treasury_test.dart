import 'dart:ui' as ui;

import 'package:darb_mobile/features/journey/data/journey_seen_store.dart';
import 'package:darb_mobile/features/journey/domain/entities/journey.dart';
import 'package:darb_mobile/features/journey/domain/entities/leaderboard.dart';
import 'package:darb_mobile/features/journey/domain/entities/encouragement.dart';
import 'package:darb_mobile/features/journey/domain/repositories/journey_repository.dart';
import 'package:darb_mobile/features/journey/presentation/journey_cubit.dart';
import 'package:darb_mobile/features/treasury/domain/treasure.dart';
import 'package:darb_mobile/features/treasury/presentation/treasure_labels.dart';
import 'package:darb_mobile/features/treasury/presentation/treasure_viewer.dart';
import 'package:darb_mobile/features/treasury/presentation/treasury_grid.dart';
import 'package:darb_mobile/features/treasury/presentation/unlock_ceremony.dart';
import 'package:darb_mobile/features/treasury/render/model.dart';
import 'package:darb_mobile/features/treasury/render/models/models.dart';
import 'package:darb_mobile/features/treasury/render/renderer.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';

const _earned = JourneyBadge(
  code: 'JUZ_10',
  earned: true,
  progress: 10,
  target: 10,
);
const _locked = JourneyBadge(
  code: 'RECITATIONS_100',
  earned: false,
  progress: 40,
  target: 100,
);
const _unknown = JourneyBadge(
  code: 'SOMETHING_NEW',
  earned: false,
  progress: 1,
  target: 4,
);

/// Pixels of one treasure painted on a clear canvas.
Future<List<int>> _pixels(String code, {double? fill}) async {
  final recorder = ui.PictureRecorder();
  paintTreasure(
    Canvas(recorder),
    const Size.square(80),
    code: code,
    fill: fill,
  );
  final image = await recorder.endRecording().toImage(80, 80);
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Pixels lit warm by the rising light.
int _warm(List<int> rgba) {
  var count = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    if (rgba[i + 3] > 200 && rgba[i] > 120 && rgba[i] > rgba[i + 2] * 2) {
      count++;
    }
  }
  return count;
}

class _Repo implements JourneyRepository {
  List<String> badges = [];

  @override
  Future<Journey> journey(String studentId) async => Journey(
    studentId: studentId,
    fullName: 'A',
    memorizedJuz: 2,
    badges: [
      for (final code in badges)
        JourneyBadge(code: code, earned: true, progress: 1, target: 1),
    ],
  );

  @override
  Future<List<Encouragement>> encouragements(String studentId) async => [];

  @override
  Future<Leaderboard> leaderboard(String circleId, {String? studentId}) =>
      throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('26 codes, each with its own model; unknown ones share a fallback', () {
    expect(kBadgeCodes, hasLength(21));
    expect(kAwardCodes, hasLength(5));
    final models = <TreasureModel>{for (final c in kTreasureCodes) modelFor(c)};
    expect(models, hasLength(26));
    expect(models, isNot(contains(modelFor('SOMETHING_NEW'))));
    expect(modelFor('SOMETHING_NEW'), same(modelFor('ANOTHER')));
    expect(familyOf('SOMETHING_NEW'), TreasureFamily.other);
    expect(familyOf('STREAK_1000'), TreasureFamily.other);
  });

  testWidgets('a locked treasure fills with light as progress grows', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final code in ['JUZ_20', 'SOMETHING_NEW']) {
        final empty = _warm(await _pixels(code, fill: 0));
        final some = _warm(await _pixels(code, fill: 0.4));
        final most = _warm(await _pixels(code, fill: 0.9));
        expect(empty, 0, reason: code);
        expect(some, greaterThan(100), reason: code);
        expect(most, greaterThan(some), reason: code);
      }
      expect(await _pixels('JUZ_20'), isNot(await _pixels('JUZ_20', fill: 1)));
    });
  });

  test('locked text says what comes next, in all three languages', () {
    for (final code in ['en', 'ar', 'de']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final badge in kBadgeCodes) {
        final next = treasureNext(
          l10n,
          JourneyBadge(code: badge, earned: false, progress: 0, target: 25),
        );
        expect(next, isNotEmpty, reason: '$code $badge');
        expect(treasureName(l10n, badge), isNot(l10n.badgeUnknown));
      }
      for (final award in kAwardCodes) {
        expect(treasureName(l10n, award), isNotEmpty, reason: '$code $award');
      }
      expect(treasureName(l10n, 'SOMETHING_NEW'), l10n.badgeUnknown);
    }
  });

  test('how a badge is earned never addresses the reader', () {
    final you = {
      'en': RegExp(r'\b(you|your)\b', caseSensitive: false),
      'de': RegExp(r'\b(du|dein\w*|komm|sammle|sei)\b', caseSensitive: false),
      'ar': RegExp('معلمك|عُد|احضر |اجمع|وحضرتها'),
    };
    for (final MapEntry(:key, :value) in you.entries) {
      final l10n = lookupAppLocalizations(Locale(key));
      for (final code in kTreasureCodes) {
        expect(treasureHow(l10n, code), isNot(matches(value)), reason: code);
      }
    }
  });

  testWidgets('screen readers hear name, state and progress', (tester) async {
    await pumpShot(
      tester,
      still: true,
      child: const TreasuryGrid(badges: [_earned, _locked, _unknown]),
    );
    expect(find.bySemanticsLabel('Little gate, earned'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Crystal chime, not earned yet, 40 of 100'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Badge, not earned yet, 1 of 4'),
      findsOneWidget,
    );
    expect(find.text('More'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap opens the viewer, which turns when dragged', (
    tester,
  ) async {
    await pumpShot(tester, child: const TreasuryGrid(badges: [_locked]));
    await tester.tap(find.text('Crystal chime'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TreasureViewer), findsOneWidget);
    expect(find.text('60 more recitations light it up'), findsOneWidget);
    final paint = find.descendant(
      of: find.byType(TreasureStage),
      matching: find.byType(CustomPaint),
    );
    TreasurePainter painter() =>
        tester.widget<CustomPaint>(paint).painter! as TreasurePainter;
    final before = painter().turn.value;
    await tester.drag(find.byType(TreasureStage), const Offset(120, 0));
    expect(painter().turn.value.dx, greaterThan(before.dx + 0.5));
    // It moves on its own, and stops when closed.
    final time = painter().clock.value;
    await tester.pump(const Duration(seconds: 1));
    expect(painter().clock.value, greaterThan(time));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with animations disabled nothing moves or assembles', (
    tester,
  ) async {
    await pumpShot(
      tester,
      still: true,
      child: const TreasuryGrid(badges: [_earned]),
    );
    expect(tester.hasRunningAnimations, isFalse);
    showUnlockCeremony(
      tester.element(find.byType(TreasuryGrid)),
      'JUZ_10',
    ).ignore();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(UnlockCeremony), findsNothing);
    await tester.tap(find.text('Little gate'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TreasureViewer), findsOneWidget);
    // The tap's own ripple fades first.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the grid itself never animates', (tester) async {
    await pumpShot(
      tester,
      child: const TreasuryGrid(badges: [_earned, _locked]),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the unlocking ends within 4 s and can be skipped', (
    tester,
  ) async {
    await pumpShot(tester, child: const TreasuryGrid(badges: [_earned]));
    final context = tester.element(find.byType(TreasuryGrid));
    showUnlockCeremony(context, 'JUZ_10').ignore();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(UnlockCeremony), findsOneWidget);
    await tester.tap(find.byType(UnlockCeremony));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(UnlockCeremony), findsNothing);
    showUnlockCeremony(context, 'JUZ_10').ignore();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(UnlockCeremony), findsNothing);
  });

  test('each badge unlocks once per student, even if it drops out', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    final repo = _Repo()..badges = ['JUZ_1'];
    Future<JourneyReady> visit(String student) async {
      final cubit = JourneyCubit(
        repository: repo,
        seenStore: JourneySeenStore(),
        studentId: student,
      );
      await cubit.load();
      final state = cubit.state as JourneyReady;
      await cubit.close();
      return state;
    }

    expect((await visit('s1')).celebration, isNull, reason: 'first visit');
    repo.badges = ['JUZ_1', 'COMEBACK'];
    expect((await visit('s1')).celebration!.badges, ['COMEBACK']);
    expect((await visit('s1')).celebration, isNull);
    repo.badges = ['JUZ_1'];
    expect((await visit('s1')).celebration, isNull);
    repo.badges = ['JUZ_1', 'COMEBACK', 'STREAK_7'];
    final back = await visit('s1');
    expect(back.celebration!.badges, ['STREAK_7']);
    expect(back.earnedOrder, ['JUZ_1', 'COMEBACK', 'STREAK_7']);
    expect((await visit('s2')).celebration, isNull, reason: 'own memory');
  });
}
