import 'package:darb_mobile/core/ui/invite_codes_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads mosque invite codes from a flat map', () {
    final bundle = InviteCodeBundle.fromMap({
      'adminInviteCode': 'ADM',
      'teacherInviteCode': 'TEA',
      'studentInviteCode': 'STU',
    });
    expect(bundle.admin, 'ADM');
    expect(bundle.teacher, 'TEA');
    expect(bundle.student, 'STU');
    expect(bundle.copyText, contains('ADM'));
  });

  test('reads onboard invite codes from nested mosque payload', () {
    final bundle = InviteCodeBundle.fromMap({
      'inviteCode': 'ADM2',
      'teacherInviteCode': 'TEA2',
      'studentInviteCode': 'STU2',
      'mosque': {'name': 'Noor'},
    });
    expect(bundle.admin, 'ADM2');
    expect(bundle.teacher, 'TEA2');
    expect(bundle.student, 'STU2');
  });
}
