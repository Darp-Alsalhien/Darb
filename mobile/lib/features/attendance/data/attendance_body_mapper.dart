import '../domain/entities/attendance_create_input.dart';
import '../domain/entities/excuse_input.dart';

/// Attendance.scheduled_start is NOT NULL in the database.
const kDefaultAttendanceScheduledStart = '16:00';

Map<String, dynamic> attendanceCreateBody(AttendanceCreateInput input) {
  final body = <String, dynamic>{
    'enrollmentId': input.enrollmentId,
    'circleId': input.circleId,
    'sessionDate': input.sessionDate,
    'status': input.status,
    'scheduledStart':
        (input.scheduledStart != null && input.scheduledStart!.isNotEmpty)
            ? input.scheduledStart
            : kDefaultAttendanceScheduledStart,
  };
  if (input.actualCheckIn != null && input.actualCheckIn!.isNotEmpty) {
    body['actualCheckIn'] = input.actualCheckIn;
  }
  if (input.minutesLate != null) {
    body['minutesLate'] = input.minutesLate;
  }
  if (input.absenceReason != null && input.absenceReason!.isNotEmpty) {
    body['absenceReason'] = input.absenceReason;
  }
  if (input.excuseDocumentUrl != null &&
      input.excuseDocumentUrl!.isNotEmpty) {
    body['excuseDocumentUrl'] = input.excuseDocumentUrl;
  }
  if (input.parentNotified != null) {
    body['parentNotified'] = input.parentNotified;
  }
  if (input.recordedBy != null && input.recordedBy!.isNotEmpty) {
    body['recordedBy'] = input.recordedBy;
  }
  return body;
}

Map<String, dynamic> excuseBody(ExcuseInput input) {
  final body = <String, dynamic>{};
  if (input.absenceReason != null && input.absenceReason!.isNotEmpty) {
    body['absenceReason'] = input.absenceReason;
  }
  if (input.excuseDocumentUrl != null &&
      input.excuseDocumentUrl!.isNotEmpty) {
    body['excuseDocumentUrl'] = input.excuseDocumentUrl;
  }
  return body;
}

Map<String, dynamic> attendanceUpdateBody(AttendanceUpdateInput input) {
  final body = <String, dynamic>{};
  if (input.status != null && input.status!.isNotEmpty) {
    body['status'] = input.status;
  }
  if (input.actualCheckIn != null && input.actualCheckIn!.isNotEmpty) {
    body['actualCheckIn'] = input.actualCheckIn;
  }
  if (input.minutesLate != null) {
    body['minutesLate'] = input.minutesLate;
  }
  if (input.parentNotified != null) {
    body['parentNotified'] = input.parentNotified;
  }
  if (input.absenceReason != null && input.absenceReason!.isNotEmpty) {
    body['absenceReason'] = input.absenceReason;
  }
  if (input.excuseDocumentUrl != null &&
      input.excuseDocumentUrl!.isNotEmpty) {
    body['excuseDocumentUrl'] = input.excuseDocumentUrl;
  }
  if (input.auditReason != null) {
    body['auditReason'] = input.auditReason;
  }
  return body;
}
