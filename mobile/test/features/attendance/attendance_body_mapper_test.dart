import 'package:darb_mobile/features/attendance/data/attendance_body_mapper.dart';
import 'package:darb_mobile/features/attendance/domain/entities/attendance_create_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('attendance create fills required scheduledStart', () {
    final body = attendanceCreateBody(
      const AttendanceCreateInput(
        enrollmentId: 'e',
        circleId: 'c',
        sessionDate: '2026-12-19',
        status: AttendanceStatus.present,
      ),
    );

    expect(body['scheduledStart'], kDefaultAttendanceScheduledStart);
  });
}
