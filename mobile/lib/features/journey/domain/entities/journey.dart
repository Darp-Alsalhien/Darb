import 'package:equatable/equatable.dart';

import 'path_world.dart';

/// `GET /journey/student/{studentId}`.
final class Journey extends Equatable {
  const Journey({
    required this.studentId,
    required this.fullName,
    required this.memorizedJuz,
    this.totalJuz = 30,
    this.totalPoints = 0,
    this.level = const JourneyLevel(),
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.week = const JourneyWeek(),
    this.history = const [],
    this.badges = const [],
    this.nextGoal,
    this.circles = const [],
    this.pathWorld = PathWorld.valley,
  });

  final String studentId;
  final String fullName;
  final int memorizedJuz;
  final int totalJuz;
  final int totalPoints;
  final JourneyLevel level;
  final int currentStreak;
  final int longestStreak;
  final JourneyWeek week;

  /// Oldest week first.
  final List<WeekPoints> history;
  final List<JourneyBadge> badges;
  final NextGoal? nextGoal;
  final List<CircleRef> circles;
  final PathWorld pathWorld;

  Journey withWorld(PathWorld world) => Journey(
    studentId: studentId,
    fullName: fullName,
    memorizedJuz: memorizedJuz,
    totalJuz: totalJuz,
    totalPoints: totalPoints,
    level: level,
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    week: week,
    history: history,
    badges: badges,
    nextGoal: nextGoal,
    circles: circles,
    pathWorld: world,
  );

  @override
  List<Object?> get props => [
    studentId,
    fullName,
    memorizedJuz,
    totalJuz,
    totalPoints,
    level,
    currentStreak,
    longestStreak,
    week,
    history,
    badges,
    nextGoal,
    circles,
    pathWorld,
  ];
}

final class JourneyLevel extends Equatable {
  const JourneyLevel({
    this.number = 1,
    this.pointsInLevel = 0,
    this.pointsForNext = 100,
  });

  final int number;
  final int pointsInLevel;
  final int pointsForNext;

  @override
  List<Object?> get props => [number, pointsInLevel, pointsForNext];
}

final class JourneyWeek extends Equatable {
  const JourneyWeek({
    this.start = '',
    this.end = '',
    this.points = 0,
    this.sessionsAttended = 0,
    this.sessionsScheduled = 0,
    this.recitations = 0,
  });

  final String start;
  final String end;
  final int points;
  final int sessionsAttended;
  final int sessionsScheduled;
  final int recitations;

  @override
  List<Object?> get props => [
    start,
    end,
    points,
    sessionsAttended,
    sessionsScheduled,
    recitations,
  ];
}

final class WeekPoints extends Equatable {
  const WeekPoints({required this.weekStart, required this.points});

  /// `YYYY-MM-DD`
  final String weekStart;
  final int points;

  @override
  List<Object?> get props => [weekStart, points];
}

final class JourneyBadge extends Equatable {
  const JourneyBadge({
    required this.code,
    required this.earned,
    required this.progress,
    required this.target,
  });

  final String code;
  final bool earned;
  final int progress;
  final int target;

  @override
  List<Object?> get props => [code, earned, progress, target];
}

final class NextGoal extends Equatable {
  const NextGoal({required this.id, required this.title, this.dueDate});

  final String id;
  final String title;
  final String? dueDate;

  @override
  List<Object?> get props => [id, title, dueDate];
}

final class CircleRef extends Equatable {
  const CircleRef({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
