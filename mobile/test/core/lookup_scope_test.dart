import 'package:darb_mobile/core/ui/lookup_scope.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const teacherA = LookupOption(
    id: 'teacher-a',
    label: 'Teacher A',
    extra: {'mosqueId': 'mosque-a'},
  );
  const teacherB = LookupOption(
    id: 'teacher-b',
    label: 'Teacher B',
    extra: {'mosqueId': 'mosque-b'},
  );
  const enrollmentA = LookupOption(
    id: 'enroll-a',
    label: 'Student A',
    extra: {'circleId': 'circle-a', 'studentId': 'student-a'},
  );
  const enrollmentB = LookupOption(
    id: 'enroll-b',
    label: 'Student B',
    extra: {'circleId': 'circle-b', 'studentId': 'student-b'},
  );
  const circleA = LookupOption(id: 'circle-a', label: 'Circle A');
  const circleB = LookupOption(id: 'circle-b', label: 'Circle B');

  test('teachersForMosque keeps only the selected mosque teachers', () {
    expect(
      teachersForMosque(const [teacherA, teacherB], 'mosque-b').map((t) => t.id),
      ['teacher-b'],
    );
  });

  test('teachersForMosque returns empty when no teacher belongs to the mosque', () {
    expect(teachersForMosque(const [teacherA], 'mosque-b'), isEmpty);
  });

  test('enrollmentsForCircle keeps only enrollments in the selected circle', () {
    expect(
      enrollmentsForCircle(const [enrollmentA, enrollmentB], 'circle-a')
          .map((e) => e.id),
      ['enroll-a'],
    );
  });

  test('circlesForStudent keeps only circles the student is enrolled in', () {
    expect(
      circlesForStudent(
        const [circleA, circleB],
        const [enrollmentA],
        'student-a',
      ).map((c) => c.id),
      ['circle-a'],
    );
  });

  test('circlesForStudent ignores non-active enrollments', () {
    const pending = LookupOption(
      id: 'enroll-pending',
      label: 'Student A pending',
      extra: {
        'circleId': 'circle-b',
        'studentId': 'student-a',
        'status': 'PENDING',
      },
    );
    expect(
      circlesForStudent(
        const [circleA, circleB],
        const [enrollmentA, pending],
        'student-a',
      ).map((c) => c.id),
      ['circle-a'],
    );
  });
}
