import 'dart:convert';
import 'dart:io';

import 'package:darb_mobile/core/l10n/enum_labels.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _statuses = [
  'PRESENT',
  'LATE',
  'ABSENT',
  'EXCUSED',
  'HOLIDAY',
  'ACTIVE',
  'PENDING',
  'REJECTED',
  'APPROVED',
  'COMPLETED',
  'IN_PROGRESS',
  'PLANNING',
  'PAUSED',
  'ENDED',
  'ARCHIVED',
  'CANCELLED',
  'PAID',
  'PARTIAL',
  'OVERDUE',
  'WAIVED',
  'REFUNDED',
  'SENT',
  'READ',
  'DELIVERED',
  'FAILED',
  'WITHDRAWN',
];

void main() {
  test('statusLabel localizes every status and replaces unknown values', () {
    for (final code in ['en', 'ar', 'de']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final raw in _statuses) {
        final label = statusLabel(l10n, raw);
        expect(label, isNot(raw), reason: '$code $raw');
        expect(label, isNot(l10n.statusUnknown), reason: '$code $raw');
        expect(
          statusLabel(l10n, raw.toLowerCase()),
          label,
          reason: '$code $raw lower case',
        );
        expect(enumLabel(l10n, raw), label, reason: '$code $raw enumLabel');
      }
      expect(statusLabel(l10n, 'FOO_BAR'), l10n.statusUnknown);
      expect(enumLabel(l10n, 'Some name'), 'Some name');
    }
  });

  test('the three arb files have the same key set', () {
    Set<String> keys(String path) =>
        (jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>)
            .keys
            .toSet();
    final en = keys('lib/l10n/app_en.arb');
    expect(keys('lib/l10n/app_ar.arb'), en);
    expect(keys('lib/l10n/app_de.arb'), en);
  });
}
