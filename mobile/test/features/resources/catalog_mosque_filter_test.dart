import 'package:darb_mobile/app/nav/role_nav.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SUPER_ADMIN catalog lists filter by the selected mosque', () {
    expect(catalogUsesClientMosqueFilter('SUPER_ADMIN'), isTrue);
  });

  test('PARENT catalog lists stay child-scoped without a first-mosque filter', () {
    expect(catalogUsesClientMosqueFilter('PARENT'), isFalse);
  });

  test('TEACHER catalog lists stay API-scoped without a teacher-circle map', () {
    expect(catalogUsesClientMosqueFilter('TEACHER'), isFalse);
  });

  test('MOSQUE_ADMIN catalog lists stay API-scoped', () {
    expect(catalogUsesClientMosqueFilter('MOSQUE_ADMIN'), isFalse);
  });
}
