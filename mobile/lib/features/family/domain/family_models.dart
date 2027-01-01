/// What a parent reads about a child, as the API delivers it.
library;

String _text(Object? value) => value?.toString() ?? '';

String? _optional(Object? value) {
  final text = value?.toString() ?? '';
  return text.isEmpty ? null : text;
}

int _number(Object? value) => value is num ? value.toInt() : 0;

/// `GET /parent-students/my-children`.
final class Child {
  const Child({
    required this.id,
    required this.name,
    this.mosqueName,
    this.memorizedJuz = 0,
  });

  factory Child.fromJson(Map<String, dynamic> json) => Child(
    id: _text(json['id']),
    name: _text(json['fullName']),
    mosqueName: _optional(json['mosqueName']),
    memorizedJuz: _number(json['memorizedJuz']),
  );

  final String id;
  final String name;
  final String? mosqueName;
  final int memorizedJuz;
}

/// `GET /attendance/student/{id}`.
final class AttendanceEntry {
  const AttendanceEntry({
    required this.id,
    required this.date,
    required this.status,
    this.circleName = '',
    this.start = '',
    this.absenceReason,
    this.excusedByFamily = false,
  });

  factory AttendanceEntry.fromJson(Map<String, dynamic> json) =>
      AttendanceEntry(
        id: _text(json['id']),
        date: _text(json['sessionDate']),
        status: _text(json['status']),
        circleName: _text(json['circleName']),
        start: _text(json['scheduledStart']),
        absenceReason: _optional(json['absenceReason']),
        excusedByFamily: json['excuseSelfSubmitted'] == true,
      );

  final String id;

  /// `YYYY-MM-DD`
  final String date;
  final String status;
  final String circleName;
  final String start;
  final String? absenceReason;
  final bool excusedByFamily;

  /// Only an absence without an excuse can be excused.
  bool get canExcuse => status == 'ABSENT';

  /// An excuse sent by the family, or by the student, that staff have not
  /// confirmed yet.
  bool get excuseWaiting => status == 'EXCUSED' && excusedByFamily;
}

/// `GET /goals/student/{id}`.
final class ChildGoal {
  const ChildGoal({
    required this.id,
    required this.title,
    this.status = 'IN_PROGRESS',
    this.dueDate,
    this.completedDate,
  });

  factory ChildGoal.fromJson(Map<String, dynamic> json) => ChildGoal(
    id: _text(json['id']),
    title: _text(json['title']),
    status: _optional(json['status']) ?? 'IN_PROGRESS',
    dueDate: _optional(json['dueDate']),
    completedDate: _optional(json['completedDate']),
  );

  final String id;
  final String title;
  final String status;
  final String? dueDate;
  final String? completedDate;

  bool get completed => status == 'COMPLETED';
  bool get open => status == 'IN_PROGRESS' || status == 'OVERDUE';

  bool isPast(String today) =>
      status == 'OVERDUE' ||
      (status == 'IN_PROGRESS' &&
          dueDate != null &&
          dueDate!.compareTo(today) < 0);
}

/// `GET /memorization/student/{id}`.
final class Recitation {
  const Recitation({
    required this.id,
    required this.surah,
    required this.ayahFrom,
    required this.ayahTo,
    this.date = '',
    this.grade,
    this.selfReported = false,
    this.verified = false,
    this.teacherNotes,
  });

  factory Recitation.fromJson(Map<String, dynamic> json) => Recitation(
    id: _text(json['id']),
    surah: _number(json['surahNumber']),
    ayahFrom: _number(json['ayahFrom']),
    ayahTo: _number(json['ayahTo']),
    date: _text(json['sessionDate']),
    grade: _optional(json['grade']),
    selfReported: json['selfReported'] == true,
    verified: json['verified'] == true,
    teacherNotes: _optional(json['teacherNotes']),
  );

  final String id;
  final int surah;
  final int ayahFrom;
  final int ayahTo;
  final String date;
  final String? grade;
  final bool selfReported;
  final bool verified;
  final String? teacherNotes;

  /// Logged by the student, or not graded, until a teacher has looked.
  bool get waiting => !verified && (selfReported || grade == null);
}

/// A teacher's award: `GET /achievements/student/{id}`.
final class Award {
  const Award({required this.id, required this.type, required this.title});

  factory Award.fromJson(Map<String, dynamic> json) => Award(
    id: _text(json['id']),
    type: _text(json['type']),
    title: _text(json['title']),
  );

  final String id;
  final String type;
  final String title;
}
