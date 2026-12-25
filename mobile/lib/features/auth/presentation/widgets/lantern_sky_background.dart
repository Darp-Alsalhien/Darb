import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';

/// Ambient sky. Glow is painted by [LanternGlow] around the emblem, never here.
///
/// Usage: `LanternSkyBackground(child: page)`
class LanternSkyBackground extends StatelessWidget {
  const LanternSkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = dark
        ? Color.lerp(tokens.sky, tokens.surface, 0.62)!
        : Color.lerp(
            Color.lerp(tokens.sky, tokens.surface, 0.55)!,
            tokens.gold,
            0.045,
          )!;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              top,
              Color.lerp(top, tokens.sky, 0.28)!,
              Color.lerp(top, tokens.sky, 0.58)!,
              Color.lerp(top, tokens.sky, 0.82)!,
              tokens.sky,
            ],
            stops: const [0.0, 0.22, 0.48, 0.74, 1.0],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Soft radial glow centred on [child] by layout, not by a guessed percentage.
///
/// Usage: `LanternGlow(radius: 140, child: DarbMark(size: 56))`
class LanternGlow extends StatelessWidget {
  const LanternGlow({
    required this.child,
    this.radius = 128,
    super.key,
  });

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _GlowPainter(
          color: dark ? tokens.lantern : tokens.gold,
          radius: radius,
          peak: dark ? 0.42 : 0.16,
        ),
        child: child,
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({
    required this.color,
    required this.radius,
    required this.peak,
  });

  final Color color;
  final double radius;
  final double peak;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: peak),
          color.withValues(alpha: peak * 0.62),
          color.withValues(alpha: peak * 0.32),
          color.withValues(alpha: peak * 0.14),
          color.withValues(alpha: peak * 0.05),
          color.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.18, 0.38, 0.58, 0.78, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.peak != peak;
}
