import 'package:equatable/equatable.dart';

/// `GET /journey/circle/{circleId}/leaderboard` as students and parents see it.
final class Leaderboard extends Equatable {
  const Leaderboard({
    required this.circleId,
    this.weekStart = '',
    this.weekEnd = '',
    this.participants = 0,
    this.top = const [],
    this.me,
    this.challenge = const CircleChallenge(),
  });

  final String circleId;
  final String weekStart;
  final String weekEnd;
  final int participants;

  /// At most three rows.
  final List<LeaderboardEntry> top;

  /// Null while the student has no points this week (not ranked).
  final LeaderboardMe? me;
  final CircleChallenge challenge;

  @override
  List<Object?> get props => [
    circleId,
    weekStart,
    weekEnd,
    participants,
    top,
    me,
    challenge,
  ];
}

final class LeaderboardEntry extends Equatable {
  const LeaderboardEntry({
    required this.rank,
    required this.displayName,
    required this.points,
    this.isMe = false,
  });

  final int rank;
  final String displayName;
  final int points;
  final bool isMe;

  @override
  List<Object?> get props => [rank, displayName, points, isMe];
}

final class LeaderboardMe extends Equatable {
  const LeaderboardMe({required this.rank, required this.points});

  final int rank;
  final int points;

  @override
  List<Object?> get props => [rank, points];
}

final class CircleChallenge extends Equatable {
  const CircleChallenge({
    this.targetPoints = 0,
    this.currentPoints = 0,
    this.completed = false,
  });

  final int targetPoints;
  final int currentPoints;
  final bool completed;

  @override
  List<Object?> get props => [targetPoints, currentPoints, completed];
}
