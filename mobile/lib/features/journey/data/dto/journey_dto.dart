import '../../../../core/error/failure.dart';
import '../../domain/entities/encouragement.dart';
import '../../domain/entities/journey.dart';
import '../../domain/entities/leaderboard.dart';
import '../../domain/entities/path_world.dart';

Journey journeyFromJson(Map<String, dynamic> json) {
  final level = _map(json['level']);
  final week = _map(json['week']);
  final goal = _map(json['nextGoal']);
  return Journey(
    studentId: _required(json, 'studentId'),
    fullName: _text(json['fullName']),
    memorizedJuz: _int(json['memorizedJuz']).clamp(0, 30),
    totalJuz: _int(json['totalJuz'], 30),
    totalPoints: _int(json['totalPoints']),
    level: level == null
        ? const JourneyLevel()
        : JourneyLevel(
            number: _int(level['number'], 1),
            pointsInLevel: _int(level['pointsInLevel']),
            pointsForNext: _int(level['pointsForNext'], 100),
          ),
    currentStreak: _int(json['currentStreak']),
    longestStreak: _int(json['longestStreak']),
    week: week == null
        ? const JourneyWeek()
        : JourneyWeek(
            start: _text(week['start']),
            end: _text(week['end']),
            points: _int(week['points']),
            sessionsAttended: _int(week['sessionsAttended']),
            sessionsScheduled: _int(week['sessionsScheduled']),
            recitations: _int(week['recitations']),
          ),
    history: [
      for (final row in _list(json['history']))
        WeekPoints(
          weekStart: _text(row['weekStart']),
          points: _int(row['points']),
        ),
    ],
    badges: [
      for (final row in _list(json['badges']))
        JourneyBadge(
          code: _text(row['code']),
          earned: row['earned'] == true,
          progress: _int(row['progress']),
          target: _int(row['target']),
        ),
    ],
    nextGoal: goal == null
        ? null
        : NextGoal(
            id: _text(goal['id']),
            title: _text(goal['title']),
            dueDate: goal['dueDate']?.toString(),
          ),
    circles: [
      for (final row in _list(json['circles']))
        CircleRef(id: _text(row['id']), name: _text(row['name'])),
    ],
    pathWorld: PathWorld.parse(json['pathWorld']),
  );
}

Leaderboard leaderboardFromJson(Map<String, dynamic> json) {
  final me = _map(json['me']);
  final challenge = _map(json['challenge']);
  return Leaderboard(
    circleId: _required(json, 'circleId'),
    weekStart: _text(json['weekStart']),
    weekEnd: _text(json['weekEnd']),
    participants: _int(json['participants']),
    top: [
      for (final row in _list(json['top']).take(3))
        LeaderboardEntry(
          rank: _int(row['rank']),
          displayName: _text(row['displayName']),
          points: _int(row['points']),
          // Jackson may name a record's `isMe` either way.
          isMe: row['isMe'] == true || row['me'] == true,
        ),
    ],
    me: me == null
        ? null
        : LeaderboardMe(rank: _int(me['rank']), points: _int(me['points'])),
    challenge: challenge == null
        ? const CircleChallenge()
        : CircleChallenge(
            targetPoints: _int(challenge['targetPoints']),
            currentPoints: _int(challenge['currentPoints']),
            completed: challenge['completed'] == true,
          ),
  );
}

/// Null for a code this app version does not know.
Encouragement? encouragementFromJson(Map<String, dynamic> json) {
  final code = EncouragementCode.tryParse(json['code']?.toString());
  if (code == null) return null;
  return Encouragement(
    id: _text(json['id']),
    studentId: _text(json['studentId']),
    code: code,
    parentName: _text(json['parentName']),
    createdAt: DateTime.tryParse(_text(json['createdAt'])),
  );
}

String _required(Map<String, dynamic> json, String key) {
  final value = _text(json[key]);
  if (value.isEmpty) throw ServerFailure('Missing $key');
  return value;
}

String _text(Object? value) => value?.toString() ?? '';

int _int(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

Map<String, dynamic>? _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

Iterable<Map<String, dynamic>> _list(Object? value) => value is List
    ? value.whereType<Map>().map(Map<String, dynamic>.from)
    : const [];
