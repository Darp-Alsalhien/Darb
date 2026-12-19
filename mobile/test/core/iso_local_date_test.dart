import 'package:darb_mobile/core/ui/form_guards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('isIsoLocalDate accepts a real calendar day', () {
    expect(isIsoLocalDate('2026-12-31'), isTrue);
  });

  test('isIsoLocalDate rejects ISO datetimes and overflow days', () {
    expect(isIsoLocalDate('2026-12-31T00:00:00'), isFalse);
    expect(isIsoLocalDate('2026-02-31'), isFalse);
    expect(isIsoLocalDate('12/31/2026'), isFalse);
    expect(isIsoLocalDate(''), isFalse);
  });
}
