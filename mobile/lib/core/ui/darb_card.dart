import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_mark.dart';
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
    this.heroPathBand,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final DarbCardTone tone;

  /// Distance from the card top reserved for the hero path drawing.
  final double? heroPathBand;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(
      tokens.radius >= DarbRadius.card ? DarbRadius.card : tokens.radius,
    );
    final inset = padding ?? const EdgeInsets.all(DarbSpace.md);
    final content = Padding(padding: inset, child: child);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    final Widget body;
    switch (tone) {
      case DarbCardTone.hero:
        body = Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroPathPainter(
                  gold: tokens.heroGold,
                  rtl: rtl,
                  bandHeight: heroPathBand,
                ),
              ),
            ),
            DefaultTextStyle.merge(
              style: TextStyle(color: tokens.onHero),
              child: IconTheme.merge(
                data: IconThemeData(color: tokens.onHero),
                child: content,
              ),
            ),
          ],
        );
      case DarbCardTone.sunken:
      case DarbCardTone.surface:
        body = content;
    }

    final decoration = BoxDecoration(
      borderRadius: radius,
      color: switch (tone) {
        DarbCardTone.surface => tokens.surface,
        DarbCardTone.sunken => tokens.sunken,
        DarbCardTone.hero => null,
      },
      gradient: tone == DarbCardTone.hero
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tokens.heroTop, tokens.heroBottom],
            )
          : null,
    );

    final card = Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: decoration,
        child: onTap == null
            ? body
            : InkWell(
                onTap: onTap,
                child: body,
              ),
      ),
    );

    if (tokens.shadow.a == 0 || tone != DarbCardTone.surface) {
      return card;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: tokens.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: card,
    );
  }
}

class _HeroPathPainter extends CustomPainter {
  _HeroPathPainter({required this.gold, required this.rtl, this.bandHeight});

  final Color gold;
  final bool rtl;
  final double? bandHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    double x(double t) => rtl ? size.width * (1 - t) : size.width * t;

    // Shallow path across the upper trailing band so body text stays clear.
    final band = bandHeight;
    final enterY = band == null
        ? size.height * 0.20
        : math.min(size.height * 0.20, band * 0.72);
    final leaveY = band == null
        ? size.height * 0.16
        : math.min(size.height * 0.16, band * 0.60);
    final crestY = band == null
        ? math.max(10.0, size.height * 0.08)
        : math.max(10.0, math.min(size.height * 0.08, band * 0.32));
    final crestT = 0.74;

    final path = Path()
      ..moveTo(x(0), enterY)
      ..cubicTo(
        x(0.28),
        enterY - size.height * 0.02,
        x(0.52),
        crestY + size.height * 0.02,
        x(crestT),
        crestY,
      )
      ..cubicTo(
        x(0.86),
        crestY,
        x(0.94),
        leaveY,
        x(1),
        leaveY,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = gold.withValues(alpha: 0.40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round,
    );

    const nuqta = 7.0;
    final crest = Offset(x(crestT), crestY);
    canvas.save();
    canvas.translate(crest.dx - nuqta / 2, crest.dy - nuqta * 0.68);
    canvas.drawPath(
      nuqtaPath(const Size(nuqta, nuqta * 1.35)),
      Paint()..color = gold.withValues(alpha: 0.92),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeroPathPainter oldDelegate) =>
      oldDelegate.gold != gold ||
      oldDelegate.rtl != rtl ||
      oldDelegate.bandHeight != bandHeight;
}
