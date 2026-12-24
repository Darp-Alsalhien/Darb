import 'package:darb_mobile/core/ui/iso_options.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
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

  test('countryLabel localizes every ISO code in en, ar and de', () {
    const germany = {
      'en': 'Germany',
      'ar': 'ألمانيا',
      'de': 'Deutschland',
    };
    for (final code in ['en', 'ar', 'de']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final iso in kIsoCountryCodes) {
        final label = countryLabel(l10n, iso);
        expect(label, isNotEmpty, reason: '$code $iso');
        expect(label, isNot(iso), reason: '$code $iso');
      }
      expect(countryLabel(l10n, 'de'), germany[code]);
      expect(countryLabel(l10n, 'Freitext'), 'Freitext');
      expect(countryLabel(l10n, ''), '');
    }
  });
}
