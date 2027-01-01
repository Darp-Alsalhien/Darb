import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../data/journey_seen_store.dart';
import '../domain/celebration.dart';
import '../domain/entities/encouragement.dart';
import '../domain/entities/journey.dart';
import '../domain/entities/leaderboard.dart';
import '../domain/entities/path_world.dart';
import '../domain/repositories/journey_repository.dart';

sealed class JourneyState extends Equatable {
  const JourneyState();

  @override
  List<Object?> get props => const [];
}

final class JourneyLoading extends JourneyState {
  const JourneyLoading();
}

final class JourneyError extends JourneyState {
  const JourneyError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class JourneyReady extends JourneyState {
  const JourneyReady({
    required this.journey,
    this.leaderboards = const {},
    this.encouragements = const [],
    this.celebration,
    this.earnedOrder = const [],
  });

  /// Earned badge codes in the order this device first saw them; the newest is
  /// last. The server sends no dates.
  final List<String> earnedOrder;

  final Journey journey;

  /// By circle id. A circle whose ranking failed to load is absent.
  final Map<String, Leaderboard> leaderboards;
  final List<Encouragement> encouragements;
  final Celebration? celebration;

  @override
  List<Object?> get props => [
    journey,
    leaderboards,
    encouragements,
    celebration,
    earnedOrder,
  ];
}

/// One student's journey for their own screens.
final class JourneyCubit extends Cubit<JourneyState> {
  JourneyCubit({
    required this._repository,
    required this._seenStore,
    required this.studentId,
  }) : super(const JourneyLoading());

  final JourneyRepository _repository;
  final JourneySeenStore _seenStore;
  final String studentId;
  var _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    bool stale() => isClosed || generation != _generation;
    // Keep what is on screen while refreshing.
    if (state is! JourneyReady) emit(const JourneyLoading());
    try {
      final journey = await _repository.journey(studentId);
      final boards = <String, Leaderboard>{};
      var encouragements = const <Encouragement>[];
      // Ranking and messages are extras: the path still shows without them.
      await Future.wait([
        for (final circle in journey.circles)
          _optional(() async {
            boards[circle.id] = await _repository.leaderboard(circle.id);
          }),
        _optional(() async {
          encouragements = await _repository.encouragements(studentId);
        }),
      ]);
      if (stale()) return;
      final (celebration, earnedOrder) = await _takeCelebration(journey);
      if (stale()) return;
      emit(
        JourneyReady(
          journey: journey,
          leaderboards: boards,
          encouragements: encouragements,
          celebration: celebration,
          earnedOrder: earnedOrder,
        ),
      );
    } on Failure catch (f) {
      if (!stale()) emit(JourneyError(f.message));
    }
  }

  /// Shows the new world at once; puts the old one back if saving fails and
  /// returns the error message.
  Future<String?> chooseWorld(PathWorld world) async {
    final before = state;
    if (before is! JourneyReady || before.journey.pathWorld == world) {
      return null;
    }
    _showWorld(world);
    try {
      await _repository.chooseWorld(world);
      return null;
    } on Failure catch (f) {
      _showWorld(before.journey.pathWorld);
      return f.message;
    }
  }

  void _showWorld(PathWorld world) {
    final current = state;
    if (isClosed || current is! JourneyReady) return;
    emit(
      JourneyReady(
        journey: current.journey.withWorld(world),
        leaderboards: current.leaderboards,
        encouragements: current.encouragements,
        earnedOrder: current.earnedOrder,
      ),
    );
  }

  Future<void> _optional(Future<void> Function() run) async {
    try {
      await run();
    } on Failure {
      // Left out of the state.
    }
  }

  /// Stores the current values, so each increase is celebrated once. A badge
  /// stays remembered even if it is missing from a later answer, so none is
  /// ever unlocked twice.
  Future<(Celebration?, List<String>)> _takeCelebration(Journey journey) async {
    final now = SeenProgress.of(journey);
    try {
      final seen = await _seenStore.read(studentId);
      final kept = SeenProgress(
        juz: now.juz,
        level: now.level,
        badges: {...?seen?.badges, ...now.badges},
      );
      if (seen != kept) await _seenStore.write(studentId, kept);
      return (
        Celebration.between(seen, now),
        [
          for (final code in kept.badges)
            if (now.badges.contains(code)) code,
        ],
      );
    } catch (_) {
      // Storage unavailable: better no celebration than a repeated one.
      return (null, now.badges.toList());
    }
  }
}
