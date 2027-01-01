import 'package:darb_mobile/features/family/domain/attention.dart';
import 'package:darb_mobile/features/family/domain/family_models.dart';
import 'package:darb_mobile/features/journey/domain/entities/journey.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 31);

JourneyWeek _week({int attended = 0, int scheduled = 2}) => JourneyWeek(
  start: '2026-12-28',
  end: '2027-01-03',
  sessionsAttended: attended,
  sessionsScheduled: scheduled,
);

AttendanceEntry _on(String date, String status) =>
    AttendanceEntry(id: date, date: date, status: status);

ChildGoal _goal(String? due, [String status = 'IN_PROGRESS']) =>
    ChildGoal(id: 'g', title: 't', dueDate: due, status: status);

/// An excuse that staff have not confirmed yet: the record is EXCUSED.
AttendanceEntry _waiting(String date, {bool byFamily = true}) =>
    AttendanceEntry(
      id: date,
      date: date,
      status: 'EXCUSED',
      excusedByFamily: byFamily,
    );

List<String> _names({
  JourneyWeek? week,
  List<AttendanceEntry>? attendance,
}) => [
  for (final kind in _kinds(week: week, attendance: attendance)) kind.name,
];

List<AttentionKind> _kinds({
  JourneyWeek? week,
  List<AttendanceEntry>? attendance,
  List<ChildGoal>? goals,
}) => [
  for (final item in attentionFor(
    today: _today,
    week: week,
    attendance: attendance,
    goals: goals,
  ))
    item.kind,
];

void main() {
  test('only an unexcused absence of this week counts', () {
    expect(
      _kinds(
        week: _week(attended: 1),
        attendance: [
          _on('2026-12-29', 'ABSENT'),
          _on('2026-12-30', 'EXCUSED'),
          _on('2026-12-22', 'ABSENT'),
        ],
      ),
      [AttentionKind.absence],
    );
  });

  test('a week without attendance, and not said twice', () {
    expect(_kinds(week: _week(), attendance: const []), [
      AttentionKind.noneAttended,
    ]);
    expect(_kinds(week: _week(), attendance: [_on('2026-12-29', 'ABSENT')]), [
      AttentionKind.absence,
    ]);
    expect(_kinds(week: _week(scheduled: 0), attendance: const []), isEmpty);
    expect(_kinds(week: _week()), isEmpty, reason: 'attendance unknown');
  });

  test('an excuse sent by the family waits for the teacher, this week', () {
    expect(
      _names(week: _week(attended: 1), attendance: [_waiting('2026-12-29')]),
      ['excuseWaiting'],
    );
    expect(
      _names(week: _week(attended: 1), attendance: [_waiting('2026-12-22')]),
      isEmpty,
      reason: 'last week',
    );
    expect(
      _names(
        week: _week(attended: 1),
        attendance: [_waiting('2026-12-29', byFamily: false)],
      ),
      isEmpty,
      reason: 'confirmed by staff, not waiting',
    );
  });

  test('waiting excuses come after absences, and no "none attended"', () {
    expect(
      _names(
        week: _week(),
        attendance: [_waiting('2026-12-30'), _on('2026-12-29', 'ABSENT')],
      ),
      ['absence', 'excuseWaiting'],
    );
    expect(
      _names(week: _week(), attendance: [_waiting('2026-12-29')]),
      ['excuseWaiting'],
    );
  });

  test('goals due within a week or already past', () {
    expect(_kinds(goals: [_goal('2026-12-31')]), [AttentionKind.goalSoon]);
    expect(_kinds(goals: [_goal('2027-01-07')]), [AttentionKind.goalSoon]);
    expect(_kinds(goals: [_goal('2027-01-08')]), isEmpty);
    expect(_kinds(goals: [_goal('2026-12-30')]), [AttentionKind.goalPast]);
    expect(_kinds(goals: [_goal(null, 'OVERDUE')]), [AttentionKind.goalPast]);
    expect(_kinds(goals: [_goal('2026-12-30', 'COMPLETED')]), isEmpty);
    expect(_kinds(goals: [_goal('2027-01-01', 'CANCELLED')]), isEmpty);
  });
}
