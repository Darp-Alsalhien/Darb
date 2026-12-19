import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('role nav matrix', () {
    test('student cannot open admin or payments', () {
      expect(roleCanAccess('STUDENT', AppDestination.admin), isFalse);
      expect(roleCanAccess('STUDENT', AppDestination.payments), isFalse);
      expect(roleCanAccess('STUDENT', AppDestination.circles), isTrue);
      expect(roleCanAccess('STUDENT', AppDestination.progress), isTrue);
    });

    test('teacher can open circles, enrollments, and progress create path', () {
      expect(roleCanAccess('TEACHER', AppDestination.circles), isTrue);
      expect(roleCanAccess('TEACHER', AppDestination.enrollments), isTrue);
      expect(roleCanAccess('TEACHER', AppDestination.progress), isTrue);
      expect(
        roleCanMutateDestination('TEACHER', AppDestination.progress),
        isTrue,
      );
      expect(roleCanAccess('TEACHER', AppDestination.payments), isFalse);
      expect(roleCanAccess('TEACHER', AppDestination.mosqueAdmins), isFalse);
    });

    test('mosque admin can open admin and payments, not mosque-admins', () {
      expect(roleCanAccess('MOSQUE_ADMIN', AppDestination.admin), isTrue);
      expect(roleCanAccess('MOSQUE_ADMIN', AppDestination.payments), isTrue);
      expect(roleCanAccess('MOSQUE_ADMIN', AppDestination.mosqueAdmins), isFalse);
    });

    test('super admin can open mosque-admins', () {
      expect(roleCanAccess('SUPER_ADMIN', AppDestination.mosqueAdmins), isTrue);
      expect(roleCanAccess('SUPER_ADMIN', AppDestination.mosques), isTrue);
    });

    test('parent can open students and progress', () {
      final items = navForRole('PARENT');
      expect(items.map((e) => e.id), contains(AppDestination.students));
      expect(items.map((e) => e.id), contains(AppDestination.progress));
      expect(items.map((e) => e.id), isNot(contains(AppDestination.admin)));
    });

    test('default landing paths match web', () {
      expect(defaultLandingPath('SUPER_ADMIN'), '/mosques');
      expect(defaultLandingPath('MOSQUE_ADMIN'), '/admin');
      expect(defaultLandingPath('TEACHER'), '/circles');
      expect(defaultLandingPath('STUDENT'), '/dashboard');
      expect(defaultLandingPath('PARENT'), '/dashboard');
    });

    test('mutate helpers match web staff/admin gates', () {
      expect(roleCanMutateStaff('TEACHER'), isTrue);
      expect(roleCanMutateStaff('STUDENT'), isFalse);
      expect(roleCanMutateCircles('MOSQUE_ADMIN'), isTrue);
      expect(roleCanMutateCircles('TEACHER'), isFalse);
      expect(
        roleCanMutateDestination('TEACHER', AppDestination.attendance),
        isTrue,
      );
      expect(
        roleCanMutateDestination('TEACHER', AppDestination.circles),
        isFalse,
      );
      expect(createPathForDestination(AppDestination.progress), '/progress/new');
      expect(
        createPathForDestination(AppDestination.attendance),
        '/attendance/roster',
      );
      expect(
        roleCanMutateDestination('MOSQUE_ADMIN', AppDestination.payments),
        isTrue,
      );
      expect(
        roleCanMutateDestination('TEACHER', AppDestination.achievements),
        isTrue,
      );
      expect(
        roleCanMutateDestination('TEACHER', AppDestination.enrollments),
        isFalse,
      );
    });

    test('excuse and invite-join match API role gates', () {
      expect(roleCanSubmitExcuse('STUDENT'), isTrue);
      expect(roleCanSubmitExcuse('PARENT'), isTrue);
      expect(roleCanSubmitExcuse('TEACHER'), isFalse);
      expect(roleCanSubmitExcuse('MOSQUE_ADMIN'), isFalse);
      expect(roleCanJoinViaInvite('TEACHER'), isTrue);
      expect(roleCanJoinViaInvite('MOSQUE_ADMIN'), isFalse);
      expect(roleCanJoinViaInvite('SUPER_ADMIN'), isFalse);
    });
  });
}
