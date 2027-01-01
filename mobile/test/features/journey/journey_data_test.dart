import 'package:darb_mobile/features/journey/data/dto/journey_dto.dart';
import 'package:darb_mobile/features/journey/domain/celebration.dart';
import 'package:darb_mobile/features/journey/domain/entities/encouragement.dart';
import 'package:darb_mobile/features/journey/domain/entities/path_world.dart';
import 'package:darb_mobile/features/memorization/data/dto/memorization_dto.dart';
import 'package:darb_mobile/features/memorization/domain/entities/memorization_session.dart';
import 'package:darb_mobile/features/resources/data/catalog_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../visual/fake_api.dart';

void main() {
  test('parses a journey', () {
    final journey = journeyFromJson(FakeApi(role: 'STUDENT').journey);
    expect(journey.memorizedJuz, 12);
    expect(journey.level.number, 4);
    expect(journey.history, hasLength(8));
    expect(journey.badges, hasLength(21));
    expect(journey.nextGoal?.title, 'Finish Surah Ya-Sin');
    expect(journey.circles.single.id, 'c1');
    expect(journey.pathWorld, PathWorld.valley);
  });

  test('accepts a null next goal and a missing or unknown world', () {
    final json = FakeApi(role: 'STUDENT', student: FakeStudent.fresh).journey;
    expect(json['nextGoal'], isNull);
    expect(journeyFromJson(json).nextGoal, isNull);
    expect(
      journeyFromJson({...json, 'pathWorld': 'SEA'}).pathWorld,
      PathWorld.sea,
    );
    expect(
      journeyFromJson({...json, 'pathWorld': 'MOON'}).pathWorld,
      PathWorld.valley,
    );
  });

  test('parses a leaderboard with and without my place', () {
    final ranked = leaderboardFromJson(FakeApi(role: 'STUDENT').leaderboard);
    expect(ranked.top, hasLength(3));
    expect(ranked.me?.rank, 4);
    final unranked = leaderboardFromJson(
      FakeApi(role: 'STUDENT', student: FakeStudent.fresh).leaderboard,
    );
    expect(unranked.me, isNull);
  });

  test('skips an unknown encouragement code', () {
    expect(encouragementFromJson({'id': '1', 'code': 'NEW_ONE'}), isNull);
    expect(
      encouragementFromJson({'id': '1', 'code': 'DUA'})?.code,
      EncouragementCode.dua,
    );
  });

  test('a self-logged recitation has a null grade and is unverified', () {
    final session = MemorizationSessionDto.fromJson({
      'id': 'h1',
      'studentId': 's1',
      'circleId': 'c1',
      'teacherId': 't1',
      'surahNumber': 36,
      'ayahFrom': 1,
      'ayahTo': 12,
      'sessionDate': '2026-12-30',
      'grade': null,
      'selfReported': true,
      'verified': false,
    }).toDomain();
    expect(session.grade, isNull);
    expect(session.selfReported, isTrue);
    expect(session.verified, isFalse);

    final item = mapCatalogItem({
      'id': 'h1',
      'surahNumber': 36,
      'grade': null,
      'selfReported': true,
      'verified': false,
    });
    expect(item.title, 'Surah 36');
    expect(item.fields, isNot(contains('grade')));
    expect(item.fields['selfReported'], 'true');
  });

  test('a student never sends a grade', () {
    final body = memorizationSelfReportBody(
      const MemorizationCreateInput(
        studentId: 's1',
        circleId: 'c1',
        teacherId: 't1',
        surahNumber: 36,
        ayahFrom: 1,
        ayahTo: 12,
        sessionDate: '2026-12-30',
        grade: RecitationGrade.excellent,
        tajweedScore: 99,
      ),
    );
    expect(body.keys, isNot(contains('grade')));
    expect(body.keys, isNot(contains('tajweedScore')));
  });

  group('celebration', () {
    const seen = SeenProgress(juz: 12, level: 4, badges: {'JUZ_1'});

    test('not on the first visit', () {
      expect(Celebration.between(null, seen), isNull);
    });

    test('not when nothing went up', () {
      expect(Celebration.between(seen, seen), isNull);
      expect(
        Celebration.between(
          seen,
          const SeenProgress(juz: 11, level: 3, badges: {}),
        ),
        isNull,
      );
    });

    test('names only what increased', () {
      final found = Celebration.between(
        seen,
        const SeenProgress(juz: 13, level: 4, badges: {'JUZ_1', 'JUZ_10'}),
      )!;
      expect(found.juz, 13);
      expect(found.level, isNull);
      expect(found.badges, ['JUZ_10']);
    });
  });
}
