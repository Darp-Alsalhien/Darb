import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toneForStatus covers attendance, payment, lifecycle and grades', () {
    expect(toneForStatus('PRESENT'), StatusTone.success);
    expect(toneForStatus('late'), StatusTone.warning);
    expect(toneForStatus('ABSENT'), StatusTone.danger);
    expect(toneForStatus('EXCUSED'), StatusTone.info);
    expect(toneForStatus('HOLIDAY'), StatusTone.info);
    expect(toneForStatus('ACTIVE'), StatusTone.success);
    expect(toneForStatus('PENDING'), StatusTone.warning);
    expect(toneForStatus('REJECTED'), StatusTone.danger);
    expect(toneForStatus('COMPLETED'), StatusTone.success);
    expect(toneForStatus('IN_PROGRESS'), StatusTone.info);
    expect(toneForStatus('PLANNING'), StatusTone.info);
    expect(toneForStatus('PAUSED'), StatusTone.warning);
    expect(toneForStatus('PAID'), StatusTone.success);
    expect(toneForStatus('PARTIAL'), StatusTone.warning);
    expect(toneForStatus('OVERDUE'), StatusTone.danger);
    expect(toneForStatus('WAIVED'), StatusTone.info);
    expect(toneForStatus('REFUNDED'), StatusTone.info);
    expect(toneForStatus('SENT'), StatusTone.success);
    expect(toneForStatus('CANCELLED'), StatusTone.danger);
    expect(toneForStatus('EXCELLENT'), StatusTone.success);
    expect(toneForStatus('VERY_GOOD'), StatusTone.success);
    expect(toneForStatus('GOOD'), StatusTone.success);
    expect(toneForStatus('ACCEPTABLE'), StatusTone.info);
    expect(toneForStatus('FAIR'), StatusTone.warning);
    expect(toneForStatus('POOR'), StatusTone.danger);
    expect(toneForStatus('BEGINNER'), StatusTone.neutral);
    expect(toneForStatus('unknown-status'), StatusTone.neutral);
  });
}
