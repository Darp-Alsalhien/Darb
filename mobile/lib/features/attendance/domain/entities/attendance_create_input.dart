import 'package:equatable/equatable.dart';

/// Status values accepted by POST `/api/v1/attendance`.
abstract final class AttendanceStatus {
  static const present = 'PRESENT';
  static const late = 'LATE';
  static const absent = 'ABSENT';
  static const excused = 'EXCUSED';
  static const holiday = 'HOLIDAY';

  static const values = <String>[
    present,
    late,
    absent,
    excused,
    holiday,
  ];
}

/// Body for PUT `/api/v1/attendance/{id}`.
final class AttendanceUpdateInput extends Equatable {
  const AttendanceUpdateInput({
    this.status,
    this.actualCheckIn,
    this.minutesLate,
    this.parentNotified,
    this.absenceReason,
    this.excuseDocumentUrl,
    this.auditReason,
  });

  final String? status;
  final String? actualCheckIn;
  final int? minutesLate;
  final bool? parentNotified;
  final String? absenceReason;
  final String? excuseDocumentUrl;

  /// A super admin's reason for this one change.
  final String? auditReason;

  @override
  List<Object?> get props => [
        status,
        actualCheckIn,
        minutesLate,
        parentNotified,
        absenceReason,
        excuseDocumentUrl,
        auditReason,
      ];
}

/// Absence reason values for create/excuse payloads.
abstract final class AbsenceReason {
  static const sick = 'SICK';
  static const family = 'FAMILY';
  static const travel = 'TRAVEL';
  static const personal = 'PERSONAL';
  static const other = 'OTHER';

  static const values = <String>[
    sick,
    family,
    travel,
    personal,
    other,
  ];
}

final class AttendanceCreateInput extends Equatable {
  const AttendanceCreateInput({
    required this.enrollmentId,
    required this.circleId,
    required this.sessionDate,
    required this.status,
    this.scheduledStart,
    this.actualCheckIn,
    this.minutesLate,
    this.absenceReason,
    this.excuseDocumentUrl,
    this.parentNotified,
    this.recordedBy,
  });

  final String enrollmentId;
  final String circleId;

  /// `YYYY-MM-DD`
  final String sessionDate;

  /// One of [AttendanceStatus.values].
  final String status;

  /// `HH:mm` or `HH:mm:ss`
  final String? scheduledStart;

  /// `HH:mm` or `HH:mm:ss`
  final String? actualCheckIn;
  final int? minutesLate;

  /// One of [AbsenceReason.values] when applicable.
  final String? absenceReason;
  final String? excuseDocumentUrl;
  final bool? parentNotified;
  final String? recordedBy;

  @override
  List<Object?> get props => [
        enrollmentId,
        circleId,
        sessionDate,
        status,
        scheduledStart,
        actualCheckIn,
        minutesLate,
        absenceReason,
        excuseDocumentUrl,
        parentNotified,
        recordedBy,
      ];
}
