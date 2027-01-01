import 'package:darb_mobile/core/ui/darb_text_metrics.dart';
import 'package:darb_mobile/features/journey/domain/entities/journey.dart';
import 'package:darb_mobile/features/treasury/domain/treasure.dart';
import 'package:darb_mobile/features/treasury/presentation/treasury_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';

void main() {
  for (final locale in ['en', 'ar', 'de']) {
    testWidgets('no badge name is cut at 320, large text: $locale', (
      tester,
    ) async {
      await pumpShot(
        tester,
        locale: locale,
        size: const Size(320, 5200),
        textScale: 1.6,
        still: true,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TreasuryGrid(
            badges: [
              for (final code in kBadgeCodes)
                JourneyBadge(code: code, earned: true, progress: 1, target: 1),
            ],
          ),
        ),
      );
      final tiles = find.byType(TreasureTile);
      expect(tiles, findsNWidgets(21));
      for (var i = 0; i < 21; i++) {
        final tile = tiles.at(i);
        final name = find.descendant(of: tile, matching: find.byType(Text));
        final text = tester.widget<Text>(name);
        final context = tester.element(name);
        expect(
          darbLongestWordWidth(
            text: text.data!,
            style: text.style!,
            direction: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.maybeLocaleOf(context),
          ),
          lessThanOrEqualTo(tester.getSize(tile).width),
          reason: text.data,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
