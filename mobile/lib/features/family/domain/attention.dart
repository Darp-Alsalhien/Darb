import '../../journey/domain/entities/journey.dart';
import 'family_models.dart';

enum AttentionKind { absence, excuseWaiting, noneAttended, goalSoon, goalPast }

/// Something real a parent may want to act on.
final class AttentionItem {
  const AttentionItem(this.kind, {this.record, this.goal});

  final AttentionKind kind;
  final AttendanceEntry? record;
  final ChildGoal? goal;
}

/// A goal counts as due soon this many days ahead.
const kGoalSoonDays = 7;

String isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Unexcused absences, excuses waiting for staff, and a week without
/// attendance come from the week the server names, so they need [week]; goals
/// are compared with [today]. A source that is missing (null) adds nothing.
List<AttentionItem> attentionFor({
  required DateTime today,
  JourneyWeek? week,
  List<AttendanceEntry>? attendance,
  List<ChildGoal>? goals,
}) {
  final items = <AttentionItem>[];
  if (week != null && attendance != null) {
    bool thisWeek(AttendanceEntry record) =>
        record.date.compareTo(week.start) >= 0 &&
        record.date.compareTo(week.end) <= 0;
    final absences = [
      for (final record in attendance)
        if (record.canExcuse && thisWeek(record)) record,
    ];
    final waiting = [
      for (final record in attendance)
        if (record.excuseWaiting && thisWeek(record)) record,
    ];
    for (final record in absences) {
      items.add(AttentionItem(AttentionKind.absence, record: record));
    }
    for (final record in waiting) {
      items.add(AttentionItem(AttentionKind.excuseWaiting, record: record));
    }
    // An absence, or its excuse, already says it; it is not said twice.
    if (absences.isEmpty &&
        waiting.isEmpty &&
        week.sessionsScheduled > 0 &&
        week.sessionsAttended == 0) {
      items.add(const AttentionItem(AttentionKind.noneAttended));
    }
  }
  final now = isoDay(today);
  final soon = isoDay(
    DateTime(today.year, today.month, today.day + kGoalSoonDays),
  );
  for (final goal in goals ?? const <ChildGoal>[]) {
    if (goal.isPast(now)) {
      items.add(AttentionItem(AttentionKind.goalPast, goal: goal));
    } else if (goal.open &&
        goal.dueDate != null &&
        goal.dueDate!.compareTo(soon) <= 0) {
      items.add(AttentionItem(AttentionKind.goalSoon, goal: goal));
    }
  }
  return items;
}
