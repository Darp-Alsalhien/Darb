import 'package:darb_mobile/features/journey/presentation/widgets/living_path_view.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/world_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/shots.dart';

void main() {
  for (final locale in const ['ar', 'de']) {
    for (final (width, scale) in const [
      (390.0, 1.0),
      (320.0, 1.0),
      (320.0, 1.6),
    ]) {
      testWidgets('picker $locale at $width x$scale fills every row', (
        tester,
      ) async {
        await pumpShot(
          tester,
          locale: locale,
          size: Size(width, 2600),
          textScale: scale,
          child: WorldPicker(value: PathWorld.summit, onChanged: (_) {}),
        );
        expect(tester.takeException(), isNull);
        final picker = tester.getRect(find.byType(WorldPicker));
        final last = tester.getRect(find.byType(LivingPathView).last);
        // Full width, less the card padding.
        expect(last.width, closeTo(picker.width - 16, 1));
        await saveShot(tester, 'picker-$locale-${width.toInt()}-x$scale');
      });
    }
  }
}
