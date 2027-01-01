import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/mosque_scope.dart';
import '../../family/presentation/family_cubit.dart';
import '../data/staff_repository.dart';

final class AdminState {
  const AdminState({
    this.students = const Loadable(),
    this.circles = const Loadable(),
    this.enrollments = const Loadable(),
    this.overdue = const Loadable(),
    this.requests = const Loadable(),
    this.inviteCodes,
    this.attendance = const {},
    this.weeks = const {},
  });

  final Loadable<int> students;
  final Loadable<List<StaffCircle>> circles;
  final Loadable<List<StaffEnrollment>> enrollments;
  final Loadable<int> overdue;

  /// Join requests for a mosque admin, stuck work for a super admin.
  final Loadable<List<Map<String, dynamic>>> requests;
  final Map<String, dynamic>? inviteCodes;

  /// By circle id.
  final Map<String, Loadable<List<RosterRecord>>> attendance;
  final Map<String, Loadable<CircleWeek>> weeks;

  AdminState copyWith({
    Loadable<int>? students,
    Loadable<List<StaffCircle>>? circles,
    Loadable<List<StaffEnrollment>>? enrollments,
    Loadable<int>? overdue,
    Loadable<List<Map<String, dynamic>>>? requests,
    Map<String, dynamic>? inviteCodes,
    Map<String, Loadable<List<RosterRecord>>>? attendance,
    Map<String, Loadable<CircleWeek>>? weeks,
  }) => AdminState(
    students: students ?? this.students,
    circles: circles ?? this.circles,
    enrollments: enrollments ?? this.enrollments,
    overdue: overdue ?? this.overdue,
    requests: requests ?? this.requests,
    inviteCodes: inviteCodes ?? this.inviteCodes,
    attendance: attendance ?? this.attendance,
    weeks: weeks ?? this.weeks,
  );
}

/// Each number and list loads on its own, so one failure blanks nothing else.
final class AdminCubit extends Cubit<AdminState> {
  AdminCubit(this._staff, {required this.superAdmin, this.mosqueId})
    : super(const AdminState());

  final StaffRepository _staff;
  final bool superAdmin;
  final String? mosqueId;

  /// A super admin reads one mosque at a time.
  bool get scoped => !superAdmin || (mosqueId?.isNotEmpty ?? false);

  void _put(AdminState Function(AdminState state) change) {
    if (!isClosed) emit(change(state));
  }

  bool _here(Map<String, dynamic> raw, [Map<String, String>? circles]) =>
      mosqueId == null ||
      mosqueId!.isEmpty ||
      !superAdmin ||
      recordMatchesSelectedMosque(
        raw: raw,
        selectedMosqueId: mosqueId!,
        circleMosqueById: circles,
      );

  Future<void> load() => Future.wait([
    loadRequests(),
    if (!superAdmin) loadInviteCodes(),
    if (scoped) ...[loadStudents(), loadCircles(), loadOverdue()],
  ]);

  Future<void> loadRequests() => _run(
    state.requests,
    superAdmin ? _staff.stuckWork : _staff.joinRequests,
    (s, v) => s.copyWith(requests: v),
  );

  Future<void> loadInviteCodes() async {
    try {
      final codes = await _staff.inviteCodes();
      _put((s) => s.copyWith(inviteCodes: codes));
    } catch (_) {
      // Codes are extra; the card stays away.
    }
  }

  Future<void> loadStudents() => _run(
    state.students,
    () async => (await _staff.students()).where(_here).length,
    (s, v) => s.copyWith(students: v),
  );

  Future<void> loadOverdue() => _run(
    state.overdue,
    () async =>
        (await _staff.payments(mosqueId))
            .where((p) => '${p['status']}'.toUpperCase() == 'OVERDUE')
            .length,
    (s, v) => s.copyWith(overdue: v),
  );

  Future<void> loadCircles() async {
    await _run(
      state.circles,
      () async => [
        for (final circle in await _staff.circles())
          if (!superAdmin || circle.mosqueId == mosqueId) circle,
      ]..sort((a, b) => a.start.compareTo(b.start)),
      (s, v) => s.copyWith(circles: v),
    );
    if (isClosed) return;
    await Future.wait([
      // A super admin's enrollments are picked out by these circles.
      loadEnrollments(),
      for (final circle in state.circles.data ?? const <StaffCircle>[])
        if (circle.active) ...[loadAttendance(circle.id), loadWeek(circle.id)],
    ]);
  }

  Future<void> loadEnrollments() => _run(state.enrollments, () async {
    final rows = await _staff.enrollments();
    final circles = state.circles.data;
    if (!superAdmin) return rows;
    if (circles == null) throw StateError('circles unknown');
    final ids = {for (final c in circles) c.id};
    return rows.where((e) => ids.contains(e.circleId)).toList();
  }, (s, v) => s.copyWith(enrollments: v));

  Future<void> loadAttendance(String id) => _run(
    state.attendance[id] ?? const Loadable<List<RosterRecord>>(),
    () => _staff.recentAttendance(id),
    (s, v) => s.copyWith(attendance: {...s.attendance, id: v}),
  );

  Future<void> loadWeek(String id) => _run(
    state.weeks[id] ?? const Loadable<CircleWeek>(),
    () => _staff.week(id),
    (s, v) => s.copyWith(weeks: {...s.weeks, id: v}),
  );

  /// Throws a `Failure` when the decision was not saved.
  Future<void> reviewJoin(String id, {required bool approve}) async {
    await _staff.reviewJoin(id, approve: approve);
    await Future.wait([loadRequests(), if (scoped) loadStudents()]);
  }

  /// Throws a `Failure` when the decision was not saved.
  Future<void> decideEnrollment(
    String id, {
    required bool approve,
    String? auditReason,
  }) async {
    await _staff.decideEnrollment(
      id,
      approve: approve,
      auditReason: auditReason,
    );
    await loadEnrollments();
  }

  /// Keeps what is shown while it reads again.
  Future<void> _run<T>(
    Loadable<T> old,
    Future<T> Function() request,
    AdminState Function(AdminState state, Loadable<T> value) write,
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
