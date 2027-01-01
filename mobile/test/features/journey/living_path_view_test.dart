import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/features/journey/presentation/widgets/living_path_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool still = true,
  AppThemeId theme = AppThemeId.sanctuaryDay,
}) => MaterialApp(
  theme: AppTheme.build(theme),
  builder: (context, inner) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: Directionality(textDirection: direction, child: inner!),
  ),
  home: Scaffold(body: Center(child: child)),
);

T _painter<T extends CustomPainter>(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType<T>()
    .first;

void main() {
  for (final (juz, lit, next) in const [(0, 0, 1), (12, 12, 1), (30, 30, 0)]) {
    testWidgets('$juz juz: $lit lit, $next next, labelled', (tester) async {
      await tester.pumpWidget(
        _host(
          LivingPathView(memorizedJuz: juz, semanticsLabel: '$juz of 30 juz'),
        ),
      );
      final states = _painter<TrailPainter>(tester).states;
      expect(states, hasLength(30));
      int count(StationState s) => states.where((x) => x == s).length;
      expect(count(StationState.lit), lit);
      expect(count(StationState.next), next);
      expect(count(StationState.dim), 30 - lit - next);
      expect(find.bySemanticsLabel('$juz of 30 juz'), findsOneWidget);
    });
  }

  testWidgets('is mirrored in RTL', (tester) async {
    await tester.pumpWidget(
      _host(
        const LivingPathView(memorizedJuz: 3, semanticsLabel: 'path'),
        direction: TextDirection.rtl,
      ),
    );
    expect(_painter<TrailPainter>(tester).rtl, isTrue);
    expect(_painter<MotionPainter>(tester).rtl, isTrue);
    expect(_painter<SceneLayerPainter>(tester).rtl, isTrue);
  });

  for (final world in PathWorld.values) {
    testWidgets('${world.name} is a still picture without animations', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LivingPathView(
            memorizedJuz: 12,
            streak: 9,
            world: world,
            semanticsLabel: 'path',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(_painter<TrailPainter>(tester).glowOf(11), 1);
    });
  }

  testWidgets('lights up in order and then moves', (tester) async {
    await tester.pumpWidget(
      _host(
        const LivingPathView(memorizedJuz: 12, semanticsLabel: 'path'),
        still: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final trail = _painter<TrailPainter>(tester);
    expect(trail.glowOf(0), greaterThan(0));
    expect(trail.glowOf(11), 0);
    await tester.pump(LivingPathView.entryDuration);
    expect(trail.glowOf(11), 1);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('paints in every theme', (tester) async {
    for (final theme in AppThemeId.values) {
      await tester.pumpWidget(
        _host(
          const LivingPathView(memorizedJuz: 7, semanticsLabel: 'path'),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: theme.name);
    }
  });
}
