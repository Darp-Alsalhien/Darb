import 'dart:io';
import 'dart:ui' as ui;

import 'package:darb_mobile/features/journey/domain/entities/journey.dart';
import 'package:darb_mobile/features/treasury/domain/treasure.dart';
import 'package:darb_mobile/features/treasury/presentation/treasure_labels.dart';
import 'package:darb_mobile/features/treasury/presentation/treasure_viewer.dart';
import 'package:darb_mobile/features/treasury/presentation/treasury_grid.dart';
import 'package:darb_mobile/features/treasury/presentation/unlock_ceremony.dart';
import 'package:darb_mobile/features/treasury/render/renderer.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';

/// All treasures in a grid of [cell] pixels, painted once at twice the size.
Future<void> _sheet(
  String name,
  int cell, {
  double? fill,
  double time = kStillTime,
}) async {
  const columns = 7;
  final rows = ((kTreasureCodes.length + 1) / columns).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawColor(const Color(0xFFF5F1E8), BlendMode.src);
  final watch = Stopwatch()..start();
  var i = 0;
  for (final code in [...kTreasureCodes, 'SOMETHING_NEW']) {
    final rect = Rect.fromLTWH(
      (i % columns) * cell * 1.05 + cell * 0.025,
      (i ~/ columns) * cell * 1.05 + cell * 0.025,
      cell.toDouble(),
      cell.toDouble(),
    );
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.16)));
    paintTile(canvas, rect, code, locked: fill != null);
    canvas.translate(rect.left, rect.top);
    paintTreasure(canvas, rect.size, code: code, fill: fill, time: time);
    canvas.restore();
    i++;
  }
  final picture = recorder.endRecording();
  final paintedIn = watch.elapsedMilliseconds;
  final width = (columns * cell * 1.05).round();
  final height = (rows * cell * 1.05).round();
  final dir = shotsDir;
  if (dir != null) {
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
    debugPrint('$name: $i treasures recorded in $paintedIn ms');
  }
  picture.dispose();
}

const _badges = [
  JourneyBadge(code: 'STREAK_100', earned: true, progress: 100, target: 100),
  JourneyBadge(
    code: 'RECITATIONS_100',
    earned: false,
    progress: 40,
    target: 100,
  ),
];

void main() {
  for (final locale in const ['ar', 'de']) {
    for (final badge in _badges) {
      final state = badge.earned ? 'earned' : 'locked';
      testWidgets('viewer $locale $state on a phone', (tester) async {
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final (width, scale) in const [(390.0, 1.0), (320.0, 1.6)]) {
          await pumpShot(
            tester,
            locale: locale,
            size: Size(width, 844),
            textScale: scale,
            page: false,
            child: Scaffold(
              body: TreasureViewer(
                code: badge.code,
                name: treasureName(l10n, badge.code),
                how: treasureHow(l10n, badge.code),
                badge: badge,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          await saveShot(tester, 'viewer-$locale-$state-${width.toInt()}');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    testWidgets('grid $locale at 320 px and large text', (tester) async {
      await pumpShot(
        tester,
        locale: locale,
        size: const Size(320, 1900),
        textScale: 1.6,
        child: const TreasuryGrid(badges: _badges),
      );
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'grid-$locale-320-x1.6');
    });
  }

  testWidgets('unlock at four moments', (tester) async {
    for (final (i, ms) in const [200, 1100, 2150, 3500].indexed) {
      await pumpShot(
        tester,
        page: false,
        settle: false,
        child: const ColoredBox(
          color: Color(0xFF05090B),
          child: Material(
            type: MaterialType.transparency,
            child: UnlockCeremony(code: 'JUZ_30'),
          ),
        ),
      );
      await tester.pump(Duration(milliseconds: ms - 100));
      await tester.pump(const Duration(milliseconds: 100));
      // Let the caption finish fading in.
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await saveShot(tester, 'unlock-$i');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('every treasure and an unknown code paint in every state', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await _sheet('sheet-earned', 300);
      await _sheet('sheet-locked-40', 300, fill: 0.4);
      await _sheet('sheet-thumbs', 72);
    });
    expect(tester.takeException(), isNull);
  });
}
