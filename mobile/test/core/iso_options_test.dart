import 'package:darb_mobile/core/ui/iso_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ISO country codes are two uppercase letters and include SA', () {
    expect(kIsoCountryCodes, contains('SA'));
    expect(kIsoCountryCodes.every(isIsoCountryCode), isTrue);
    expect(isIsoCountryCode('Saudi Arabia'), isFalse);
    expect(normalizeIsoCountryCode('sa'), 'SA');
    expect(normalizeIsoCountryCode('Saudi Arabia'), isNull);
  });

  test('canonical timezones include Asia/Riyadh and reject free text', () {
    expect(kCanonicalTimeZones, contains('Asia/Riyadh'));
    expect(kCanonicalTimeZones, contains('UTC'));
    expect(isCanonicalTimeZone('Asia/Riyadh'), isTrue);
    expect(isCanonicalTimeZone('Riyadh'), isFalse);
  });
}
