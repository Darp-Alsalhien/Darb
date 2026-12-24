import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';

/// Visual weight of a [DarbCard].
enum DarbCardTone { surface, sunken, hero }

/// Grouped surface. Hero cards paint a teal gradient and a quiet arched path.
///
/// Usage: `DarbCard(tone: DarbCardTone.hero, child: Text('…'))`
class DarbCard extends StatelessWidget {
  const DarbCard({
    required this.child,
    this.onTap,
    this.padding,
    this.tone = DarbCardTone.surface,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final DarbCardTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(
      tokens.radius >= DarbRadius.card ? DarbRadius.card : tokens.radius,
    );
    final inset = padding ?? const EdgeInsets.all(DarbSpace.md);
    final content = Padding(padding: inset, child: child);

    Widget body;
    switch (tone) {
      case DarbCardTone.hero:
        body = ClipRRect(
          borderRadius: radius,
          child: CustomPaint(
            painter: _HeroPathPainter(gold: tokens.heroGold),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [tokens.heroTop, tokens.heroBottom],
                ),
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: tokens.onHero),
                child: IconTheme.merge(
                  data: IconThemeData(color: tokens.onHero),
                  child: content,
                ),
              ),
            ),
          ),
        );
      case DarbCardTone.sunken:
        body = DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.sunken,
            borderRadius: radius,
          ),
          child: content,
        );
      case DarbCardTone.surface:
        body = DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: radius,
            boxShadow: tokens.shadow.a == 0
                ? null
                : [
                    BoxShadow(
                      color: tokens.shadow,
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: content,
        );
    }

    if (onTap == null) return body;
    return Material(
      color: const Color(0x00000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: body,
      ),
    );
  }
}

class _HeroPathPainter extends CustomPainter {
  _HeroPathPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.78)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.28,
        size.width * 0.68,
        size.height * 0.28,
        size.width * 0.88,
        size.height * 0.78,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = gold.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroPathPainter oldDelegate) =>
      oldDelegate.gold != gold;
}
