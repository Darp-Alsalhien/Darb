import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';
import 'world_scene.dart';

/// Sea of Light: a dhow sails from beacon to beacon, leaving a wake of light
/// under the moon.
///
/// 5 the moon path, 10 palm islets, 15 glowing water, 20 lighthouse,
/// 25 aurora, 30 sunrise.
class SeaWorld extends WorldScene {
  const SeaWorld();

  static const _horizon = 0.27;
  static const _moonX = 0.24;

  @override
  PathWorld get world => PathWorld.sea;

  @override
  String? get shaderAsset => 'shaders/water.frag';

  @override
  List<Offset> get route => const [
    Offset(0.86, 0.93),
    Offset(0.56, 0.96),
    Offset(0.20, 0.91),
    Offset(0.10, 0.80),
    Offset(0.36, 0.75),
    Offset(0.70, 0.79),
    Offset(0.91, 0.69),
    Offset(0.74, 0.59),
    Offset(0.44, 0.63),
    Offset(0.14, 0.59),
    Offset(0.15, 0.49),
    Offset(0.42, 0.47),
    Offset(0.70, 0.49),
    Offset(0.89, 0.42),
    Offset(0.72, 0.355),
    Offset(0.45, 0.35),
  ];

  @override
  void paintFar(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final sunrise = data.milestone >= 6;
    paintSky(
      canvas,
      size,
      sunrise
          ? const [
              Color(0xFF39447C),
              Color(0xFFF0A36B),
              Color(0xFF1D5E78),
              Color(0xFF062538),
            ]
          : const [
              Color(0xFF04122A),
              Color(0xFF134464),
              Color(0xFF0A3550),
              Color(0xFF03131F),
            ],
      const [0, _horizon - 0.01, _horizon, 1],
    );
    paintStars(
      canvas,
      size,
      sunrise ? 10 : 50,
      Colors.white.withValues(alpha: 0.65),
      height: _horizon - 0.04,
    );
    final moon = Offset(w * _moonX, h * 0.12);
    if (sunrise) {
      final sun = Offset(w * 0.62, h * _horizon);
      glowAt(canvas, sun, w * 0.55, const Color(0xFFFFD08A), 0.8);
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(0, 0, w, h * _horizon))
        ..drawCircle(sun, w * 0.12, Paint()..color = const Color(0xFFFFE6AE))
        ..restore();
    }
    glowAt(canvas, moon, w * 0.2, Colors.white, 0.25);
    canvas.drawCircle(moon, w * 0.05, Paint()..color = const Color(0xFFF5F2E4));
    if (data.milestone >= 1) {
      // The moon path on the water.
      final random = math.Random(9);
      final glint = Paint()..strokeCap = StrokeCap.round;
      for (var i = 0; i < 70; i++) {
        final k = i / 70;
        final y = h * (_horizon + 0.01 + k * (1 - _horizon));
        final spread = w * (0.02 + 0.13 * k);
        final x = w * _moonX + (random.nextDouble() - 0.5) * spread * 2;
        final half = w * (0.008 + random.nextDouble() * 0.022);
        canvas.drawLine(
          Offset(x - half, y),
          Offset(x + half, y),
          glint
            ..strokeWidth = 1.4
            ..color = const Color(0xFFF5F2E4)
                .withValues(alpha: 0.55 * (1 - k * 0.6)),
        );
      }
    }
    if (data.milestone >= 5 && !sunrise) {
      for (final (y, color) in const [
        (0.09, Color(0xFF4FE0B0)),
        (0.15, Color(0xFF7AA8FF)),
      ]) {
        final ribbon = Path()
          ..moveTo(-24, h * y)
          ..cubicTo(
            w * 0.3,
            h * (y - 0.08),
            w * 0.6,
            h * (y + 0.08),
            w + 24,
            h * (y - 0.04),
          );
        for (var k = 5; k > 0; k--) {
          canvas.drawPath(
            ribbon,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = k * 6.0
              ..color = color.withValues(alpha: 0.07),
          );
        }
      }
    }
  }

  @override
  void paintAtmosphere(
    Canvas canvas,
    Size size,
    SceneData data,
    double t,
    ui.FragmentShader? shader,
  ) {
    if (shader == null) return;
    final sunrise = data.milestone >= 6;
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, t)
      ..setFloat(3, 0.35 + data.milestone * 0.07)
      ..setFloat(4, sunrise ? 1.0 : 0.55)
      ..setFloat(5, sunrise ? 0.82 : 0.9)
      ..setFloat(6, sunrise ? 0.56 : 0.95)
      ..setFloat(7, _horizon)
      ..setFloat(8, sunrise ? 0.62 : _moonX);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  void paintMid(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final land = Paint()..color = const Color(0xFF02101A);
    if (data.milestone >= 2) {
      for (final (x, y, s) in const [
        (0.86, _horizon, 1.0),
        (0.04, 0.70, 0.9),
        (0.55, 0.555, 0.55),
      ]) {
        final c = Offset(w * x, h * y);
        canvas.drawOval(
          Rect.fromCenter(center: c, width: w * 0.2 * s, height: w * 0.05 * s),
          land,
        );
        final top = c + Offset(w * 0.01 * s, -w * 0.12 * s);
        final palm = Paint()
          ..color = land.color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3 * s;
        canvas.drawLine(c, top, palm);
        for (final (dx, dy) in const [
          (-0.06, 0.02),
          (-0.035, -0.03),
          (0.035, -0.03),
          (0.06, 0.02),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(top.dx, top.dy)
              ..quadraticBezierTo(
                top.dx + w * dx * 0.6 * s,
                top.dy - w * 0.04 * s,
                top.dx + w * dx * s,
                top.dy + w * dy * s,
              ),
            palm,
          );
        }
      }
    }
    if (data.milestone >= 4) {
      final base = Offset(w * 0.66, h * _horizon);
      canvas
        ..drawOval(
          Rect.fromCenter(center: base, width: w * 0.16, height: w * 0.04),
          land,
        )
        ..drawPath(
          Path()
            ..moveTo(base.dx - w * 0.028, base.dy)
            ..lineTo(base.dx - w * 0.016, base.dy - w * 0.16)
            ..lineTo(base.dx + w * 0.016, base.dy - w * 0.16)
            ..lineTo(base.dx + w * 0.028, base.dy)
            ..close(),
          Paint()..color = const Color(0xFFD9E4E6),
        );
      glowAt(canvas, base - Offset(0, w * 0.18), w * 0.12, data.gold, 0.8);
      canvas.drawCircle(
        base - Offset(0, w * 0.175),
        w * 0.016,
        Paint()..color = const Color(0xFFFFF0B8),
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
    final metric = trail(size).computeMetrics().first;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (var d = 0.0; d < metric.length; d += 9) {
      canvas.drawCircle(metric.getTangentForOffset(d)!.position, 1, dot);
    }
    if (data.lit > 1) {
      // The wake of light left behind.
      final sailed = metric.extractPath(
        0,
        metric.length * (data.lit - 1) / (kStationCount - 1) * glow.first,
      );
      final wake = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (final (width, alpha) in const [
        (0.07, 0.10),
        (0.035, 0.2),
        (0.008, 0.8),
      ]) {
        canvas.drawPath(
          sailed,
          wake
            ..strokeWidth = w * width
            ..color = const Color(0xFF7FF2E0).withValues(alpha: alpha),
        );
      }
    }
    final points = stations(size);
    final r = w * 0.024;
    for (var i = 0; i < points.length; i++) {
      final c = points[i];
      final state = states[i];
      final g = glow[i];
      // Island.
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(0, r * 0.8),
          width: r * 2.6,
          height: r,
        ),
        Paint()
          ..color = state == StationState.dim
              ? const Color(0xFF3B6272)
              : const Color(0xFF8A7650),
      );
      final top = c - Offset(0, r * 0.9);
      if (g > 0) glowAt(canvas, top, r * 3.4, data.gold, 0.6 * g);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - r * 0.45, c.dy + r * 0.7)
          ..lineTo(c.dx - r * 0.22, c.dy - r * 0.7)
          ..lineTo(c.dx + r * 0.22, c.dy - r * 0.7)
          ..lineTo(c.dx + r * 0.45, c.dy + r * 0.7)
          ..close(),
        Paint()
          ..color = state == StationState.dim
              ? const Color(0xFF7C98A4)
              : const Color(0xFFF1EBDA),
      );
      canvas
        ..drawCircle(
          top,
          r * 0.45,
          Paint()
            ..color = switch (state) {
              StationState.lit => Color.lerp(
                const Color(0xFF12303F),
                const Color(0xFFFFE9A0),
                g,
              )!,
              StationState.next => const Color(0xFFB8A25E),
              StationState.dim => const Color(0xFF12303F),
            },
        )
        ..drawCircle(
          top,
          r * 0.45,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Colors.white.withValues(
              alpha: state == StationState.dim ? 0.55 : 0.95,
            ),
        );
    }
  }

  @override
  void paintMotion(Canvas canvas, Size size, SceneData data, double t) {
    final w = size.width;
    final h = size.height;
    final points = stations(size);
    paintParticles(canvas, [
      if (data.milestone >= 3)
        ...drift(
          Rect.fromLTRB(0, h * 0.4, w, h),
          34,
          t,
          const Color(0xFF6FFFE9),
          radius: w * 0.01,
          sway: w * 0.02,
        ),
    ]);
    // The dhow rides the swell beside the last beacon reached.
    final at = math.max(0, data.lit - 1);
    final bob = math.sin(t * math.pi * 2 * 4);
    final ahead = points[math.min(at + 1, kStationCount - 1)] - points[at];
    final facing = ahead.dx < 0 ? -1.0 : 1.0;
    final c = points[at] + Offset(0, -w * 0.085 + bob * w * 0.008);
    final s = w * 0.075;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..scale(facing, 1)
      ..rotate(bob * 0.05);
    glowAt(canvas, Offset(0, s * 0.2), s * 1.4, data.gold, 0.35);
    canvas
      ..drawPath(
        Path()
          ..moveTo(-s * 0.75, s * 0.25)
          ..lineTo(s * 0.95, s * 0.12)
          ..quadraticBezierTo(s * 0.55, s * 0.62, s * 0.05, s * 0.62)
          ..quadraticBezierTo(-s * 0.55, s * 0.6, -s * 0.75, s * 0.25)
          ..close(),
        Paint()..color = const Color(0xFF9A6A3C),
      )
      ..drawLine(
        Offset(0, s * 0.3),
        Offset(0, -s * 0.85),
        Paint()
          ..color = const Color(0xFFF1EBDA)
          ..strokeWidth = 1.4,
      )
      ..drawPath(
        Path()
          ..moveTo(-s * 0.42, -s * 0.55)
          ..lineTo(s * 0.55, -s * 0.95)
          ..quadraticBezierTo(s * 0.5, -s * 0.25, s * 0.12, s * 0.05)
          ..close(),
        Paint()..color = const Color(0xFFFFF6DC),
      )
      ..restore();
  }
}
