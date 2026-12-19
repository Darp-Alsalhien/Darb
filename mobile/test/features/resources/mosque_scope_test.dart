import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:darb_mobile/core/network/mosque_scope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const selected = 'mosque-a';

  group('recordMatchesSelectedMosque', () {
    test('keeps records whose mosqueId matches the selected mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'mosqueId': 'mosque-a'},
          selectedMosqueId: selected,
        ),
        isTrue,
      );
    });

    test('drops records whose mosqueId belongs to another mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'mosqueId': 'mosque-b'},
          selectedMosqueId: selected,
        ),
        isFalse,
      );
    });

    test('keeps attendance when circleId maps to the selected mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'circleId': 'circle-a'},
          selectedMosqueId: selected,
          circleMosqueById: {'circle-a': 'mosque-a', 'circle-b': 'mosque-b'},
        ),
        isTrue,
      );
    });

    test('drops attendance when circleId maps to another mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'circleId': 'circle-b'},
          selectedMosqueId: selected,
          circleMosqueById: {'circle-a': 'mosque-a', 'circle-b': 'mosque-b'},
        ),
        isFalse,
      );
    });

    test('drops attendance with no mosqueId when circle map is missing', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'circleId': 'circle-a'},
          selectedMosqueId: selected,
        ),
        isFalse,
      );
    });

    test('keeps parent-student rows when studentId maps to the selected mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'studentId': 'stu-a', 'id': 'link-1'},
          selectedMosqueId: selected,
          studentMosqueById: {'stu-a': 'mosque-a', 'stu-b': 'mosque-b'},
        ),
        isTrue,
      );
    });

    test('drops parent-student rows when studentId maps to another mosque', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'studentId': 'stu-b', 'id': 'link-2'},
          selectedMosqueId: selected,
          studentMosqueById: {'stu-a': 'mosque-a', 'stu-b': 'mosque-b'},
        ),
        isFalse,
      );
    });

    test('drops lookup rows that omit mosqueId when a mosque is selected', () {
      expect(
        recordMatchesSelectedMosque(
          raw: {'id': 'row-1'},
          selectedMosqueId: selected,
        ),
        isFalse,
      );
    });
  });

  group('destinationRequiresMosqueScope', () {
    test('SUPER_ADMIN attendance requires a selected mosque', () {
      expect(
        destinationRequiresMosqueScope(
          role: 'SUPER_ADMIN',
          destination: AppDestination.attendance,
        ),
        isTrue,
      );
    });

    test('MOSQUE_ADMIN attendance does not require the fleet mosque picker', () {
      expect(
        destinationRequiresMosqueScope(
          role: 'MOSQUE_ADMIN',
          destination: AppDestination.attendance,
        ),
        isFalse,
      );
    });

    test('SUPER_ADMIN messages stay personal and unscoped', () {
      expect(
        destinationRequiresMosqueScope(
          role: 'SUPER_ADMIN',
          destination: AppDestination.messages,
        ),
        isFalse,
      );
    });

    test('SUPER_ADMIN notifications stay personal and unscoped', () {
      expect(
        destinationRequiresMosqueScope(
          role: 'SUPER_ADMIN',
          destination: AppDestination.notifications,
        ),
        isFalse,
      );
    });
  });
}
