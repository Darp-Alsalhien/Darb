import 'package:flutter_bloc/flutter_bloc.dart';

import '../../family/presentation/family_cubit.dart';
import '../data/staff_repository.dart';

/// The grade a teacher just gave, on its way or saved.
final class GradeMark {
  const GradeMark({this.grade, this.saving = false, this.failed = false});

  /// Null when the recitation is still waiting.
  final String? grade;
  final bool saving;
  final bool failed;
}

final class TeacherState {
  const TeacherState({
    this.circles = const Loadable(),
    this.enrollments = const Loadable(),
    this.attendance = const {},
    this.recitations = const {},
    this.weeks = const {},
    this.grades = const {},
  });

  final Loadable<List<StaffCircle>> circles;
  final Loadable<List<StaffEnrollment>> enrollments;

  /// By circle id.
  final Map<String, Loadable<List<RosterRecord>>> attendance;
  final Map<String, Loadable<List<StaffRecitation>>> recitations;
  final Map<String, Loadable<CircleWeek>> weeks;

  /// By recitation id.
  final Map<String, GradeMark> grades;

  TeacherState copyWith({
    Loadable<List<StaffCircle>>? circles,
    Loadable<List<StaffEnrollment>>? enrollments,
    Map<String, Loadable<List<RosterRecord>>>? attendance,
    Map<String, Loadable<List<StaffRecitation>>>? recitations,
    Map<String, Loadable<CircleWeek>>? weeks,
    Map<String, GradeMark>? grades,
  }) => TeacherState(
    circles: circles ?? this.circles,
    enrollments: enrollments ?? this.enrollments,
    attendance: attendance ?? this.attendance,
    recitations: recitations ?? this.recitations,
    weeks: weeks ?? this.weeks,
    grades: grades ?? this.grades,
  );
}

final class TeacherCubit extends Cubit<TeacherState> {
  TeacherCubit(this._staff, {this.teacherId}) : super(const TeacherState());

  final StaffRepository _staff;
  final String? teacherId;

  void _put(TeacherState Function(TeacherState state) change) {
    if (!isClosed) emit(change(state));
  }

  Future<void> load() async {
    await Future.wait([loadCircles(), loadEnrollments()]);
  }

  Future<void> loadEnrollments() => _run(
    state.enrollments,
    _staff.enrollments,
    (s, v) => s.copyWith(enrollments: v),
  );

  Future<void> loadCircles() async {
    await _run(
      state.circles,
      () async => [
        for (final circle in await _staff.circles())
          if (circle.active &&
              (teacherId == null || circle.teacherId == teacherId))
            circle,
      ]..sort((a, b) => a.start.compareTo(b.start)),
      (s, v) => s.copyWith(circles: v),
    );
    if (isClosed) return;
    await Future.wait([
      for (final circle in state.circles.data ?? const <StaffCircle>[]) ...[
        loadAttendance(circle.id),
        loadRecitations(circle.id),
        loadWeek(circle.id),
      ],
    ]);
  }

  Future<void> loadAttendance(String id) => _run(
    state.attendance[id] ?? const Loadable<List<RosterRecord>>(),
    () => _staff.recentAttendance(id),
    (s, v) => s.copyWith(attendance: {...s.attendance, id: v}),
  );

  Future<void> loadRecitations(String id) => _run(
    state.recitations[id] ?? const Loadable<List<StaffRecitation>>(),
    () => _staff.recitations(id),
    (s, v) => s.copyWith(recitations: {...s.recitations, id: v}),
  );

  Future<void> loadWeek(String id) => _run(
    state.weeks[id] ?? const Loadable<CircleWeek>(),
    () => _staff.week(id),
    (s, v) => s.copyWith(weeks: {...s.weeks, id: v}),
  );

  /// Shows the grade at once. A failure puts the recitation back as it was.
  /// Grading again replaces the grade.
  Future<void> grade(StaffRecitation item, String grade) async {
    final before = state.grades[item.id]?.grade;
    void mark(GradeMark value) =>
        _put((s) => s.copyWith(grades: {...s.grades, item.id: value}));
    mark(GradeMark(grade: grade, saving: true));
    try {
      await _staff.grade(item.id, grade);
    } catch (_) {
      mark(GradeMark(grade: before, failed: true));
      return;
    }
    mark(GradeMark(grade: grade));
    // Points and the ranking follow the grade.
    await loadWeek(item.circleId);
  }

  /// Keeps what is shown while it reads again.
  Future<void> _run<T>(
    Loadable<T> old,
    Future<T> Function() request,
    TeacherState Function(TeacherState state, Loadable<T> value) write,
  ) async {
    if (old.failed) _put((s) => write(s, Loadable(data: old.data)));
    try {
      final data = await request();
      _put((s) => write(s, Loadable(data: data)));
    } catch (_) {
      _put((s) => write(s, Loadable(data: old.data, failed: true)));
    }
  }
}
