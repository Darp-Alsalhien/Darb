import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:darb_mobile/features/resources/data/resource_list_paths.dart';
import 'package:darb_mobile/features/workspace/domain/entities/workspace_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profileStudent = WorkspaceProfile(
    profileId: 'p1',
    studentId: 'stu-1',
  );
  const profileParent = WorkspaceProfile(
    profileId: 'p2',
    parentStudentIds: ['child-1', 'child-2'],
  );
  const profileTeacher = WorkspaceProfile(
    profileId: 'p3',
    teacherId: 'tch-1',
    mosqueId: 'mos-1',
  );

  group('resourceListPath attendance', () {
    test('student uses student-scoped path', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: profileStudent,
          role: 'STUDENT',
        ),
        '/api/v1/attendance/student/stu-1',
      );
    });

    test('parent without selected child returns null for fan-out', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: profileParent,
          role: 'PARENT',
        ),
        isNull,
      );
    });

    test('parent uses selected child path when provided', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: profileParent,
          role: 'PARENT',
          selectedStudentId: 'child-2',
        ),
        '/api/v1/attendance/student/child-2',
      );
    });

    test('staff uses collection path', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: profileTeacher,
          role: 'TEACHER',
        ),
        '/api/v1/attendance',
      );
    });

    test('student without studentId returns null (no staff 403)', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: const WorkspaceProfile(profileId: 'empty'),
          role: 'STUDENT',
        ),
        isNull,
      );
    });
  });

  group('circle attendance is staff only', () {
    for (final (profile, role, expected) in const [
      (profileStudent, 'STUDENT', '/api/v1/attendance/student/stu-1'),
      (profileParent, 'PARENT', null),
    ]) {
      test('$role never gets the circle path', () {
        expect(
          resourceListPath(
            destination: AppDestination.attendance,
            profile: profile,
            role: role,
            selectedCircleId: 'cir-1',
          ),
          expected,
        );
      });
    }
  });

  group('resourceListPath students', () {
    test('parent uses my-children', () {
      expect(
        resourceListPath(
          destination: AppDestination.students,
          profile: profileParent,
          role: 'PARENT',
        ),
        '/api/v1/parent-students/my-children',
      );
    });

    test('staff uses students collection', () {
      expect(
        resourceListPath(
          destination: AppDestination.students,
          profile: profileTeacher,
          role: 'TEACHER',
        ),
        '/api/v1/students',
      );
    });
  });

  group('resourceListPath progress', () {
    test('mosque admin admin list uses join-requests', () {
      expect(
        resourceListPath(
          destination: AppDestination.admin,
          role: 'MOSQUE_ADMIN',
        ),
        '/api/v1/mosque-admins/join-requests',
      );
    });

    test('super admin reports use selected mosque', () {
      expect(
        resourceListPath(
          destination: AppDestination.reports,
          role: 'SUPER_ADMIN',
          selectedMosqueId: 'mos-9',
        ),
        '/api/v1/reports/mosque/mos-9',
      );
    });

    test('staff without studentId returns null (datasource aggregates circles)',
        () {
      expect(
        resourceListPath(
          destination: AppDestination.progress,
          profile: profileTeacher,
          role: 'TEACHER',
        ),
        isNull,
      );
    });

    test('staff with selected student uses student memorization path', () {
      expect(
        resourceListPath(
          destination: AppDestination.progress,
          profile: profileTeacher,
          role: 'TEACHER',
          selectedStudentId: 'stu-9',
        ),
        '/api/v1/memorization/student/stu-9',
      );
    });

    test('circle filter uses circle attendance path', () {
      expect(
        resourceListPath(
          destination: AppDestination.attendance,
          profile: profileTeacher,
          role: 'TEACHER',
          selectedCircleId: 'cir-1',
        ),
        '/api/v1/attendance/circle/cir-1',
      );
    });

    test('staff achievements with selected student uses student path', () {
      expect(
        resourceListPath(
          destination: AppDestination.achievements,
          profile: profileTeacher,
          role: 'TEACHER',
          selectedStudentId: 'stu-9',
        ),
        '/api/v1/achievements/student/stu-9',
      );
    });
  });
}
