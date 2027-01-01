import 'dart:io';
import 'dart:ui' as ui;

import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/living_path_view.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/worlds/worlds.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Every world paints at every stage. With `DARB_SHOTS=/abs/dir` it also
/// writes one PNG per world and stage.
void main() {
  final shots = Platform.environment['DARB_SHOTS'];

  for (final world in PathWorld.values) {
    for (final juz in const [0, 12, 30]) {
      testWidgets('${world.name} paints at $juz juz', (tester) async {
        tester.view
          ..devicePixelRatio = 2
          ..physicalSize = const Size(780, 1688);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(AppThemeId.sanctuaryNight),
            home: Scaffold(
              body: Center(
                child: RepaintBoundary(
                  key: key,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: LivingPathView(
                      memorizedJuz: juz,
                      semanticsLabel: '$juz of 30 juz',
                      world: world,
                      streak: juz == 0 ? 0 : 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        // Shader programs load off the fake clock.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('$juz of 30 juz'), findsOneWidget);
        if (shots != null) {
          await tester.runAsync(() async {
            final box =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await box.toImage(pixelRatio: 2);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$shots/world-${world.name}-$juz.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(data!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('${world.name} paints the lighting ceremony', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(780, 1688);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(AppThemeId.sanctuaryNight),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: LivingPathView(
                  memorizedJuz: 13,
                  semanticsLabel: '13 of 30 juz',
                  world: world,
                  streak: 7,
                  ceremony: const AlwaysStoppedAnimation(0.5),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      if (shots != null) {
        await tester.runAsync(() async {
          final box =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await box.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/ceremony-${world.name}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.pumpWidget(const SizedBox());
    });

    test('${world.name} keeps 30 stations apart and on screen', () {
      const size = Size(360, 450);
      final points = sceneFor(world).stations(size);
      expect(points, hasLength(30));
      for (var i = 0; i < 30; i++) {
        expect((Offset.zero & size).contains(points[i]), isTrue);
        for (var j = i + 1; j < 30; j++) {
          expect(
            (points[i] - points[j]).distance,
            greaterThan(size.width * 0.045),
            reason: 'stations $i and $j of ${world.name}',
          );
        }
      }
    });
  }
}
