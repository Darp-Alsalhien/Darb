import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';
import 'world_scene.dart';

/// Sky of Stars: a flight through space. Lit stations join into a
/// constellation and geometric star patterns that turn slowly.
///
/// 5 first rosette, 10 nebula brightens, 15 second rosette, 20 ringed planet,
/// 25 comets, 30 the great sixteen-point pattern.
class StarsWorld extends WorldScene {
  const StarsWorld();

  @override
  PathWorld get world => PathWorld.stars;

  @override
  String? get shaderAsset => 'shaders/nebula.frag';

  @override
  List<Offset> get route => const [
    Offset(0.10, 0.92),
    Offset(0.42, 0.95),
    Offset(0.80, 0.90),
    Offset(0.90, 0.79),
    Offset(0.66, 0.75),
    Offset(0.34, 0.79),
    Offset(0.11, 0.69),
    Offset(0.16, 0.56),
    Offset(0.43, 0.59),
    Offset(0.67, 0.62),
    Offset(0.89, 0.52),
    Offset(0.79, 0.39),
    Offset(0.52, 0.43),
    Offset(0.26, 0.42),
    Offset(0.11, 0.30),
    Offset(0.26, 0.19),
    Offset(0.50, 0.23),
    Offset(0.70, 0.17),
    Offset(0.56, 0.08),
  ];

  @override
  void paintFar(Canvas canvas, Size size, SceneData data) {
    paintSky(canvas, size, const [
      Color(0xFF03020F),
      Color(0xFF0C0B2B),
      Color(0xFF1A1140),
      Color(0xFF070618),
    ]);
    paintStars(
      canvas,
      size,
      160,
      Colors.white.withValues(alpha: 0.55),
      height: 1,
      width: 1.2,
    );
    paintStars(
      canvas,
      size,
      30,
      const Color(0xFFBFD4FF),
      height: 1,
      seed: 19,
      width: 2.4,
    );
  }

  @override
  void paintAtmosphere(
    Canvas canvas,
    Size size,
    SceneData data,
    double t,
    ui.FragmentShader? shader,
  ) {
    final amount =
        0.22 + (data.milestone >= 2 ? 0.2 : 0) + data.milestone * 0.03;
    final area = Offset.zero & size;
    if (shader == null) {
      glowAt(
        canvas,
        Offset(size.width * 0.6, size.height * 0.45),
        size.width * 0.7,
        const Color(0xFF7C4DCE),
        amount * 0.6,
      );
      return;
    }
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, t)
      ..setFloat(3, amount.clamp(0, 1).toDouble())
      ..setFloat(4, 0.45)
      ..setFloat(5, 0.22)
      ..setFloat(6, 0.85)
      ..setFloat(7, 0.10)
      ..setFloat(8, 0.62)
      ..setFloat(9, 0.72);
    canvas.drawRect(area, Paint()..shader = shader);
  }

  @override
  void paintMid(Canvas canvas, Size size, SceneData data) {
    if (data.milestone < 4) return;
    final w = size.width;
    final c = Offset(w * 0.85, size.height * 0.10);
    final r = w * 0.065;
    glowAt(canvas, c, r * 2.4, const Color(0xFF8FA8FF), 0.3);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          c - Offset(r, r),
          c + Offset(r, r),
          const [Color(0xFFD9C7FF), Color(0xFF3B2A78)],
        ),
    );
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(-0.35)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 3.4, height: r),
        Paint()
          ..color = data.gold.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  void paintTrail(
    Canvas canvas,
    Size size,
    SceneData data,
    List<StationState> states,
    List<double> glow,
  ) {
    final points = stations(size);
    final line = Paint()
      ..strokeWidth = 1
      ..color = const Color(0xFF9FB4FF).withValues(alpha: 0.22);
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], line);
    }
    final bright = Paint()..strokeCap = StrokeCap.round;
    for (var i = 1; i < data.lit; i++) {
      canvas
        ..drawLine(
          points[i - 1],
          points[i],
          bright
            ..strokeWidth = 7
            ..color = data.gold.withValues(alpha: 0.16 * glow[i]),
        )
        ..drawLine(
          points[i - 1],
          points[i],
          bright
            ..strokeWidth = 1.8
            ..color = data.gold.withValues(alpha: 0.9 * glow[i]),
        );
    }
    final r = size.width * 0.028;
    for (var i = 0; i < points.length; i++) {
      final c = points[i];
      final state = states[i];
      final g = glow[i];
      if (g > 0) glowAt(canvas, c, r * 3, data.gold, 0.55 * g);
      final star = starPath(c, state == StationState.dim ? r * 0.8 : r, 8);
      canvas
        ..drawPath(
          star,
          Paint()
            ..color = switch (state) {
              StationState.lit => Color.lerp(
                const Color(0xFF201A4A),
                Color.lerp(data.gold, Colors.white, 0.4),
                g,
              )!,
              StationState.next => const Color(0xFF6B5A8E),
              StationState.dim => const Color(0xFF17133A),
            },
        )
        ..drawPath(
          star,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = state == StationState.next ? 1.6 : 1
            ..color = state == StationState.dim
                ? const Color(0xFF8E9BD8)
                : Colors.white.withValues(alpha: 0.9),
        );
    }
  }

  @override
  void paintMotion(Canvas canvas, Size size, SceneData data, double t) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    void rosette(Offset c, double r, int tips, int direction, double alpha) {
      final turn = direction * t * math.pi * 2 / tips;
      line.color = data.gold.withValues(alpha: alpha);
      canvas
        ..drawPath(starPath(c, r, tips, inner: 0.72, turn: turn), line)
        ..drawPath(starPath(c, r * 0.72, tips, inner: 0.6, turn: -turn), line)
        ..drawCircle(
          c,
          r * 1.06,
          line..color = data.gold.withValues(alpha: alpha * 0.5),
        );
    }

    if (data.milestone >= 1) {
      rosette(Offset(w * 0.33, h * 0.685), w * 0.085, 8, 1, 0.55);
    }
    if (data.milestone >= 3) {
      rosette(Offset(w * 0.66, h * 0.505), w * 0.09, 12, -1, 0.55);
    }
    if (data.milestone >= 6) {
      rosette(Offset(w * 0.5, h * 0.33), w * 0.34, 16, 1, 0.45);
    }
    // Stars streaming past: the flight.
    paintParticles(canvas, [
      ...drift(
        Offset.zero & size,
        26,
        t,
        const Color(0xFFCFE0FF),
        radius: w * 0.008,
        sway: 3,
        rise: -1,
      ),
    ]);
    final comets = data.milestone >= 5 ? 3 : 1;
    for (var i = 0; i < comets; i++) {
      final k = (t * 3 + i / comets) % 1.0;
      if (k > 0.3) continue;
      final head = Offset(
        w * (0.95 - 0.25 * i - k * 1.4),
        h * (0.04 + 0.19 * i + k * 0.55),
      );
      final tail = head + Offset(w * 0.14, -h * 0.045);
      canvas.drawLine(
        head,
        tail,
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(head, tail, [
            Colors.white.withValues(alpha: 1 - k / 0.3),
            Colors.white.withValues(alpha: 0),
          ]),
      );
    }
  }
}
