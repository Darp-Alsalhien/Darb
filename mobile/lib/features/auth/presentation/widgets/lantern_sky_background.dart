import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';

/// Soft drifting stars + warm lantern glow — Lantern Night chrome.
class LanternSkyBackground extends StatefulWidget {
  const LanternSkyBackground({super.key, required this.child});

  final Widget child;

  @override
  State<LanternSkyBackground> createState() => _LanternSkyBackgroundState();
}

class _LanternSkyBackgroundState extends State<LanternSkyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _SkyPainter(
            progress: _controller.value,
            sky: tokens.sky,
            lantern: tokens.lantern,
            glow: tokens.heroGlow,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.progress,
    required this.sky,
    required this.lantern,
    required this.glow,
  });

  final double progress;
  final Color sky;
  final Color lantern;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);

    final drift = (progress - 0.5) * 12;
    final stars = [
      Offset(size.width * 0.2, size.height * 0.18 + drift),
      Offset(size.width * 0.7, size.height * 0.12 - drift),
      Offset(size.width * 0.4, size.height * 0.32 + drift * 0.5),
      Offset(size.width * 0.85, size.height * 0.28 - drift * 0.4),
      Offset(size.width * 0.55, size.height * 0.08 + drift * 0.3),
    ];
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    for (final star in stars) {
      canvas.drawCircle(star, 1.2, starPaint);
    }

    final pulse = 0.55 + 0.45 * math.sin(progress * math.pi);
    final center = Offset(size.width * 0.5, size.height * 0.22);
    canvas.drawCircle(
      center,
      90 * pulse,
      Paint()..color = glow.withValues(alpha: 0.35 * pulse),
    );
    canvas.drawCircle(
      center,
      36,
      Paint()..color = lantern.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
