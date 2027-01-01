import 'package:flutter_bloc/flutter_bloc.dart';

import '../../journey/domain/entities/encouragement.dart';
import '../../journey/domain/entities/journey.dart';
import '../../journey/domain/entities/leaderboard.dart';
import '../../journey/domain/repositories/journey_repository.dart';
import '../data/family_repository.dart';
import '../domain/family_models.dart';

/// Replaced by tests, so that "due soon" does not depend on the real date.
DateTime Function() familyClock = DateTime.now;

/// One independently loaded section. A refresh keeps what is shown.
final class Loadable<T> {
  const Loadable({this.data, this.failed = false});

  final T? data;
  final bool failed;
}

final class ChildData {
  const ChildData({
    this.journey = const Loadable(),
    this.attendance = const Loadable(),
    this.goals = const Loadable(),
    this.recitations = const Loadable(),
    this.awards = const Loadable(),
    this.encouragements = const Loadable(),
    this.boards = const {},
  });

  final Loadable<Journey> journey;
  final Loadable<List<AttendanceEntry>> attendance;
  final Loadable<List<ChildGoal>> goals;
  final Loadable<List<Recitation>> recitations;
  final Loadable<List<Award>> awards;
  final Loadable<List<Encouragement>> encouragements;

  /// By circle id.
  final Map<String, Loadable<Leaderboard>> boards;

  ChildData copyWith({
    Loadable<Journey>? journey,
    Loadable<List<AttendanceEntry>>? attendance,
    Loadable<List<ChildGoal>>? goals,
    Loadable<List<Recitation>>? recitations,
    Loadable<List<Award>>? awards,
    Loadable<List<Encouragement>>? encouragements,
    Map<String, Loadable<Leaderboard>>? boards,
  }) => ChildData(
    journey: journey ?? this.journey,
    attendance: attendance ?? this.attendance,
    goals: goals ?? this.goals,
    recitations: recitations ?? this.recitations,
    awards: awards ?? this.awards,
    encouragements: encouragements ?? this.encouragements,
    boards: boards ?? this.boards,
  );
}

enum ChildPart {
  journey,
  attendance,
  goals,
  recitations,
  awards,
  encouragements,
}

/// What the home page needs about every child.
const _overview = [ChildPart.journey, ChildPart.attendance, ChildPart.goals];

final class FamilyState {
  const FamilyState({this.children = const Loadable(), this.data = const {}});

  final Loadable<List<Child>> children;
  final Map<String, ChildData> data;

  ChildData of(String id) => data[id] ?? const ChildData();

  Child? child(String id) {
    for (final child in children.data ?? const <Child>[]) {
      if (child.id == id) return child;
    }
    return null;
  }
}

/// Without [childId] the overview of every child; with it, everything about
/// that one. It never touches the student's "last seen" values.
final class FamilyCubit extends Cubit<FamilyState> {
  FamilyCubit(this._family, this._journeys, {this.childId})
    : super(const FamilyState());

  final FamilyRepository _family;
  final JourneyRepository _journeys;
  final String? childId;

  Future<void> load() async {
    try {
      final children = await _family.children();
      if (isClosed) return;
      emit(
        FamilyState(
          children: Loadable(data: children),
          data: state.data,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        FamilyState(
          children: Loadable(data: state.children.data, failed: true),
          data: state.data,
        ),
      );
      return;
    }
    final one = childId;
    await Future.wait([
      // Nothing is requested about a child who is not linked.
      if (one != null && state.child(one) != null)
        for (final part in ChildPart.values) fetch(one, part),
      if (one == null)
        for (final child in state.children.data!)
          for (final part in _overview) fetch(child.id, part),
    ]);
  }

  Future<void> fetch(String id, ChildPart part) async {
    switch (part) {
      case ChildPart.journey:
        await _run(
          id,
          (d) => d.journey,
          (d, v) => d.copyWith(journey: v),
          () => _journeys.journey(id),
        );
        final journey = state.of(id).journey;
        if (childId != null && !journey.failed) {
          await Future.wait([
            for (final circle in journey.data?.circles ?? const <CircleRef>[])
              fetchBoard(id, circle.id),
          ]);
        }
      case ChildPart.attendance:
        await _run(
          id,
          (d) => d.attendance,
          (d, v) => d.copyWith(attendance: v),
          () => _family.attendance(id),
        );
      case ChildPart.goals:
        await _run(
          id,
          (d) => d.goals,
          (d, v) => d.copyWith(goals: v),
          () => _family.goals(id),
        );
      case ChildPart.recitations:
        await _run(
          id,
          (d) => d.recitations,
          (d, v) => d.copyWith(recitations: v),
          () => _family.recitations(id),
        );
      case ChildPart.awards:
        await _run(
          id,
          (d) => d.awards,
          (d, v) => d.copyWith(awards: v),
          () => _family.awards(id),
        );
      case ChildPart.encouragements:
        await _run(
          id,
          (d) => d.encouragements,
          (d, v) => d.copyWith(encouragements: v),
          () => _journeys.encouragements(id),
        );
    }
  }

  Future<void> fetchBoard(String id, String circleId) => _run(
    id,
    (d) => d.boards[circleId] ?? const Loadable<Leaderboard>(),
    (d, v) => d.copyWith(boards: {...d.boards, circleId: v}),
    () => _journeys.leaderboard(circleId, studentId: id),
  );

  Future<void> _run<T>(
    String id,
    Loadable<T> Function(ChildData data) read,
    ChildData Function(ChildData data, Loadable<T> value) write,
    Future<T> Function() request,
  ) async {
    void put(Loadable<T> value) {
      if (isClosed) return;
      emit(
        FamilyState(
          children: state.children,
          data: {...state.data, id: write(state.of(id), value)},
        ),
      );
    }

    if (read(state.of(id)).failed) put(Loadable(data: read(state.of(id)).data));
    try {
      put(Loadable(data: await request()));
    } catch (_) {
      put(Loadable(data: read(state.of(id)).data, failed: true));
    }
  }
}
