import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';
import 'world_scene.dart';

/// Growing Garden: bare land blooms along a water channel. Every juz plants a
/// blossoming tree.
///
/// 5 water flows, 10 grass and flowers, 15 palms and cypresses, 20 fountain,
/// 25 pavilion arches, 30 full blossom with butterflies of light.
class GardenWorld extends WorldScene {
  const GardenWorld();

  @override
  PathWorld get world => PathWorld.garden;

  @override
  List<Offset> get route => const [
    Offset(0.10, 0.90),
    Offset(0.88, 0.90),
    Offset(0.88, 0.735),
    Offset(0.12, 0.735),
    Offset(0.12, 0.570),
    Offset(0.88, 0.570),
    Offset(0.88, 0.405),
    Offset(0.14, 0.405),
  ];

  /// Straight channels with rounded corners, as in a courtyard garden.
  @override
  Path trail(Size size) {
    final pts = [
      for (final p in route) Offset(p.dx * size.width, p.dy * size.height),
    ];
    final radius = size.width * 0.07;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length - 1; i++) {
      final corner = pts[i];
      Offset towards(Offset other) {
        final d = other - corner;
        return corner + d / d.distance * math.min(radius, d.distance / 2);
      }

      final a = towards(pts[i - 1]);
      final b = towards(pts[i + 1]);
      path
        ..lineTo(a.dx, a.dy)
        ..quadraticBezierTo(corner.dx, corner.dy, b.dx, b.dy);
    }
    return path..lineTo(pts.last.dx, pts.last.dy);
  }

  Color _ground(SceneData data, Color bare, Color green) =>
      Color.lerp(bare, green, (data.milestone / 4).clamp(0.0, 1.0))!;

  @override
  void paintFar(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    paintSky(
      canvas,
      size,
      [
        const Color(0xFF17294F),
        Color.lerp(
          const Color(0xFF6E5A6E),
          const Color(0xFFE59A77),
          data.milestone / 6,
        )!,
        _ground(data, const Color(0xFF6B5136), const Color(0xFF1F5438)),
        _ground(data, const Color(0xFF45321F), const Color(0xFF0E3324)),
      ],
      const [0, 0.24, 0.32, 1],
    );
    paintStars(
      canvas,
      size,
      28,
      Colors.white.withValues(alpha: 0.6),
      height: 0.16,
    );
    final sun = Offset(w * 0.8, h * 0.12);
    glowAt(canvas, sun, w * 0.3, data.gold, 0.2 + data.milestone * 0.05);
    canvas.drawCircle(sun, w * 0.045, Paint()..color = const Color(0xFFFFE9B8));
  }

  @override
  void paintMid(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.27;
    canvas.drawPath(
      Path()
        ..moveTo(-24, horizon + h * 0.03)
        ..quadraticBezierTo(w * 0.3, horizon - h * 0.05, w * 0.6, horizon)
        ..quadraticBezierTo(
          w * 0.85,
          horizon + h * 0.03,
          w + 24,
          horizon - h * 0.02,
        )
        ..lineTo(w + 24, horizon + h * 0.07)
        ..lineTo(-24, horizon + h * 0.07)
        ..close(),
      Paint()
        ..color = _ground(
          data,
          const Color(0xFF8A6B47),
          const Color(0xFF2E6B45),
        ),
    );
    if (data.milestone >= 5) {
      final stone = Paint()..color = const Color(0xFFEADFC6);
      final shade = Paint()..color = const Color(0xFF1B3D3A);
      final base = horizon + h * 0.03;
      for (var i = 0; i < 5; i++) {
        final x = w * (0.30 + i * 0.1);
        final tall = i == 2 ? w * 0.17 : w * 0.12;
        canvas
          ..drawPath(archPath(Offset(x, base), w * 0.095, tall), stone)
          ..drawPath(archPath(Offset(x, base), w * 0.055, tall * 0.72), shade);
      }
      canvas.drawPath(
        starPath(Offset(w * 0.5, base - w * 0.2), w * 0.025, 8),
        Paint()..color = data.gold,
      );
    }
    final random = math.Random(5);
    if (data.milestone < 2) {
      final crack = Paint()
        ..color = const Color(0xFF2E2014).withValues(alpha: 0.6)
        ..strokeWidth = 1.2;
      for (var i = 0; i < 26; i++) {
        var p = Offset(
          random.nextDouble() * w,
          h * (0.36 + random.nextDouble() * 0.62),
        );
        for (var k = 0; k < 3; k++) {
          final next =
              p +
              Offset(random.nextDouble() * 16 - 8, random.nextDouble() * 10);
          canvas.drawLine(p, next, crack);
          p = next;
        }
      }
    } else {
      // Flower beds between the channels.
      const tints = [
        Color(0xFFFF9BB0),
        Color(0xFFFFE08A),
        Color(0xFFBFA6FF),
        Color(0xFFFFFFFF),
      ];
      for (final row in const [0.818, 0.653, 0.488, 0.975]) {
        for (var i = 0; i < 10 + data.milestone * 3; i++) {
          final c = Offset(
            w * (0.2 + random.nextDouble() * 0.6),
            h * (row + random.nextDouble() * 0.036 - 0.018),
          );
          canvas
            ..drawLine(
              c,
              c + Offset(0, h * 0.012),
              Paint()
                ..color = const Color(0xFF6FBF73)
                ..strokeWidth = 1.2,
            )
            ..drawPath(
              starPath(c, w * 0.012, 5, inner: 0.5),
              Paint()..color = tints[i % tints.length],
            );
        }
      }
    }
    if (data.milestone >= 3) {
      _cypress(canvas, Offset(w * 0.035, h * 0.66), w * 0.17);
      _cypress(canvas, Offset(w * 0.965, h * 0.83), w * 0.17);
      _palm(canvas, Offset(w * 0.10, h * 0.31), w * 0.17);
      _palm(canvas, Offset(w * 0.90, h * 0.32), w * 0.19);
    }
    if (data.milestone >= 4) {
      final c = Offset(w * 0.5, h * 0.345);
      final water = Paint()..color = const Color(0xFF7FE0E6);
      canvas
        ..drawOval(
          Rect.fromCenter(center: c, width: w * 0.2, height: w * 0.055),
          Paint()..color = const Color(0xFFEADFC6),
        )
        ..drawOval(
          Rect.fromCenter(center: c, width: w * 0.165, height: w * 0.035),
          water,
        )
        ..drawRect(
          Rect.fromCenter(
            center: c - Offset(0, w * 0.03),
            width: w * 0.016,
            height: w * 0.06,
          ),
          Paint()..color = const Color(0xFFEADFC6),
        );
    }
  }

  void _cypress(Canvas canvas, Offset base, double tall) {
    canvas.drawOval(
      Rect.fromCenter(
        center: base - Offset(0, tall / 2),
        width: tall * 0.28,
        height: tall,
      ),
      Paint()..color = const Color(0xFF0B2F22),
    );
  }

  void _palm(Canvas canvas, Offset base, double tall) {
    final top = base - Offset(tall * 0.08, tall);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          base.dx + tall * 0.1,
          base.dy - tall * 0.5,
          top.dx,
          top.dy,
        ),
      Paint()
        ..color = const Color(0xFF3A2A1C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = tall * 0.07,
    );
    final leaf = Paint()
      ..color = const Color(0xFF1F6B45)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = tall * 0.055;
    for (final (dx, dy) in const [
      (-0.45, 0.10),
      (-0.34, -0.18),
      (0.0, -0.30),
      (0.34, -0.18),
      (0.46, 0.12),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(
            top.dx + tall * dx * 0.5,
            top.dy + tall * (dy - 0.14),
            top.dx + tall * dx,
            top.dy + tall * dy,
          ),
        leaf,
      );
    }
  }

  @override
  void paintTrail(
    Canvas canvas,
    Size size,
    SceneData data,
    List<StationState> states,
    List<double> glow,
  ) {
    final w = size.width;
    final path = trail(size);
    final stone = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD8C9A8).withValues(alpha: 0.55);
    canvas
      ..drawPath(path, stone)
      ..drawPath(
        path,
        stone
          ..strokeWidth = w * 0.032
          ..color = data.milestone >= 1
              ? const Color(0xFF2C93A8)
              : const Color(0xFF5A4028),
      );
    final points = stations(size);
    final r = w * 0.029;
    for (var i = 0; i < points.length; i++) {
      final c = points[i];
      final g = glow[i];
      switch (states[i]) {
        case StationState.dim:
          // A seed in a small mound.
          canvas
            ..drawOval(
              Rect.fromCenter(center: c, width: r * 1.7, height: r),
              Paint()..color = const Color(0xFF3D2A18),
            )
            ..drawOval(
              Rect.fromCenter(center: c, width: r * 1.7, height: r),
              Paint()
                ..color = const Color(0xFFD8C9A8)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1,
            );
        case StationState.next:
          // A sprout.
          final stem = Paint()
            ..color = const Color(0xFFB7F08A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;
          final leaf = Paint()..color = const Color(0xFF9BE070);
          canvas
            ..drawCircle(c, r, Paint()..color = const Color(0xFF3D2A18))
            ..drawLine(c + Offset(0, r * 0.4), c - Offset(0, r * 0.6), stem)
            ..drawOval(
              Rect.fromCenter(
                center: c + Offset(-r * 0.4, -r * 0.6),
                width: r * 0.8,
                height: r * 0.45,
              ),
              leaf,
            )
            ..drawOval(
              Rect.fromCenter(
                center: c + Offset(r * 0.4, -r * 0.75),
                width: r * 0.8,
                height: r * 0.45,
              ),
              leaf,
            );
        case StationState.lit:
          // A tree that rises as it lights.
          final grow = 0.3 + 0.7 * g;
          glowAt(canvas, c, r * 3, data.gold, 0.4 * g);
          canvas.drawLine(
            c + Offset(0, r * 0.9),
            c - Offset(0, r * 0.3 * grow),
            Paint()
              ..color = const Color(0xFF6B4A2B)
              ..strokeWidth = r * 0.34,
          );
          final crown = c - Offset(0, r * 0.7 * grow);
          final green = Paint()..color = const Color(0xFF3F9E5F);
          for (final o in const [
            Offset(-0.62, 0.15),
            Offset(0.62, 0.15),
            Offset(0, -0.45),
          ]) {
            canvas.drawCircle(crown + o * (r * grow), r * 0.72 * grow, green);
          }
          final blossom = Paint()
            ..color = data.milestone >= 6
                ? const Color(0xFFFFB6C9)
                : const Color(0xFFFFE9A8);
          for (final o in const [
            Offset(-0.7, 0),
            Offset(0.55, -0.1),
            Offset(0, -0.7),
            Offset(0.05, 0.2),
          ]) {
            canvas.drawCircle(crown + o * (r * grow), r * 0.2, blossom);
          }
      }
    }
  }

  @override
  void paintMotion(Canvas canvas, Size size, SceneData data, double t) {
    final w = size.width;
    final h = size.height;
    final particles = <Particle>[];
    if (data.milestone >= 1) {
      // Light carried along the flowing water.
      final metric = trail(size).computeMetrics().first;
      for (var i = 0; i < 40; i++) {
        final k = (t * 2 + i / 40) % 1.0;
        particles.add((
          at: metric.getTangentForOffset(metric.length * k)!.position,
          radius: w * 0.011,
          color: const Color(0xFFD6FBFF).withValues(alpha: 0.75),
        ));
      }
    } else {
      particles.addAll(
        drift(
          Rect.fromLTRB(0, h * 0.4, w, h),
          14,
          t,
          const Color(0xFFE8C99A),
          radius: w * 0.008,
          sway: w * 0.05,
          alpha: 0.6,
        ),
      );
    }
    if (data.milestone >= 4) {
      for (var i = 0; i < 22; i++) {
        final k = (t * 6 + i / 22) % 1.0;
        final side = i.isEven ? 1.0 : -1.0;
        final spread = w * (0.015 + (i % 5) * 0.012);
        particles.add((
          at: Offset(
            w * 0.5 + side * spread * k,
            h * 0.345 - w * 0.06 - w * 0.22 * k * (1 - k),
          ),
          radius: w * 0.009,
          color: const Color(0xFFCFFAFF),
        ));
      }
    }
    if (data.milestone >= 6) {
      particles.addAll(
        drift(
          Offset.zero & size,
          30,
          t,
          const Color(0xFFFFBFD2),
          seed: 41,
          radius: w * 0.012,
          sway: w * 0.05,
          rise: -1,
        ),
      );
    }
    paintParticles(canvas, particles);
    // Butterflies of light.
    final butterflies = data.milestone >= 6
        ? 5
        : data.milestone >= 2
        ? 1
        : 0;
    for (var i = 0; i < butterflies; i++) {
      final a = math.pi * 2 * (t + i / butterflies);
      final c = Offset(
        w * (0.5 + 0.36 * math.cos(a + i)),
        h * (0.56 + 0.22 * math.sin(a * 2 + i * 1.7)),
      );
      final flap = 0.35 + 0.65 * math.sin(t * math.pi * 2 * 24 + i).abs();
      final wing = w * 0.024;
      final paint = Paint()..color = const Color(0xFFFFF3C4);
      glowAt(canvas, c, wing * 2.6, data.gold, 0.45);
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy)
            ..quadraticBezierTo(
              c.dx + side * wing * 1.5 * flap,
              c.dy - wing * 1.3,
              c.dx + side * wing * flap,
              c.dy + wing * 0.1,
            )
            ..quadraticBezierTo(
              c.dx + side * wing * 1.1 * flap,
              c.dy + wing,
              c.dx,
              c.dy + wing * 0.2,
            ),
          paint,
        );
      }
    }
  }
}
