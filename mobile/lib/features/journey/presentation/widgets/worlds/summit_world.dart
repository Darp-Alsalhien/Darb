import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';
import 'world_scene.dart';

/// Mountain of Light: a spiral climb above the clouds through geometric gates,
/// with sunrise at the top.
///
/// 5 sea of clouds, 10 the great gate, 15 terrace lamps, 20 distant peaks and
/// eight-point stars, 25 golden ridges, 30 sunrise.
class SummitWorld extends WorldScene {
  const SummitWorld();

  /// Size of gates, lamps and lights. The shorter side, so that a picture
  /// wider than tall does not grow them past its edges.
  static double _unit(Size size) => math.min(size.width, size.height);

  @override
  PathWorld get world => PathWorld.summit;

  static const _peak = Offset(0.5, 0.17);

  /// Two and a half turns that narrow towards the summit.
  @override
  List<Offset> get route => const [
    Offset(0.09, 0.93),
    Offset(0.50, 0.965),
    Offset(0.91, 0.90),
    Offset(0.72, 0.815),
    Offset(0.40, 0.775),
    Offset(0.16, 0.715),
    Offset(0.34, 0.645),
    Offset(0.63, 0.615),
    Offset(0.80, 0.545),
    Offset(0.62, 0.485),
    Offset(0.39, 0.455),
    Offset(0.29, 0.390),
    Offset(0.48, 0.345),
    Offset(0.65, 0.300),
    Offset(0.50, 0.225),
  ];

  @override
  void paintFar(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final rise = data.milestone / 6;
    paintSky(canvas, size, [
      Color.lerp(const Color(0xFF0B0F2E), const Color(0xFF3D4C8F), rise)!,
      Color.lerp(const Color(0xFF232A57), const Color(0xFFE88D7A), rise)!,
      Color.lerp(const Color(0xFF39406B), const Color(0xFFF6C58E), rise)!,
    ]);
    paintStars(
      canvas,
      size,
      70 - data.milestone * 9,
      Colors.white.withValues(alpha: 0.7),
      height: 0.5,
    );
    final top = Offset(_peak.dx * w, _peak.dy * h);
    glowAt(
      canvas,
      top,
      _unit(size) * (0.2 + 0.08 * data.milestone),
      data.gold,
      0.25 + 0.4 * rise,
    );
    if (data.milestone >= 6) {
      final ray = Paint()
        ..color = const Color(0xFFFFE6AE).withValues(alpha: 0.22);
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi / 9;
        canvas.drawPath(
          Path()
            ..moveTo(top.dx, top.dy)
            ..lineTo(top.dx + math.cos(a) * w, top.dy + math.sin(a) * w)
            ..lineTo(
              top.dx + math.cos(a + 0.12) * w,
              top.dy + math.sin(a + 0.12) * w,
            )
            ..close(),
          ray,
        );
      }
      canvas.drawCircle(
        top,
        _unit(size) * 0.12,
        Paint()..color = const Color(0xFFFFF0C4),
      );
    }
    if (data.milestone >= 4) {
      final far = Paint()..color = const Color(0xFF4A4E82);
      for (final (x, y, s) in const [(0.12, 0.34, 0.30), (0.9, 0.30, 0.34)]) {
        canvas.drawPath(
          Path()
            ..moveTo(w * (x - s), h * 0.62)
            ..lineTo(w * x, h * y)
            ..lineTo(w * (x + s), h * 0.62)
            ..close(),
          far,
        );
      }
      final star = Paint()
        ..style = PaintingStyle.stroke
        ..color = data.gold.withValues(alpha: 0.7);
      canvas
        ..drawPath(
          starPath(Offset(w * 0.16, h * 0.13), _unit(size) * 0.05, 8),
          star,
        )
        ..drawPath(
          starPath(Offset(w * 0.84, h * 0.09), _unit(size) * 0.035, 8),
          star,
        );
    }
  }

  Path _mountain(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(-w * 0.12, h + 24)
      ..lineTo(w * 0.06, h * 0.76)
      ..lineTo(w * 0.13, h * 0.66)
      ..lineTo(w * 0.27, h * 0.45)
      ..lineTo(w * 0.33, h * 0.37)
      ..lineTo(w * _peak.dx, h * _peak.dy)
      ..lineTo(w * 0.68, h * 0.34)
      ..lineTo(w * 0.77, h * 0.45)
      ..lineTo(w * 0.87, h * 0.58)
      ..lineTo(w * 1.12, h + 24)
      ..close();
  }

  @override
  void paintMid(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final mountain = _mountain(size);
    canvas.drawPath(
      mountain,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * _peak.dy),
          Offset(0, h),
          const [Color(0xFF5C5C8E), Color(0xFF23264A), Color(0xFF101228)],
          const [0, 0.5, 1],
        ),
    );
    // Shaded face.
    canvas.drawPath(
      Path()
        ..moveTo(w * _peak.dx, h * _peak.dy)
        ..lineTo(w * 0.68, h * 0.34)
        ..lineTo(w * 0.77, h * 0.45)
        ..lineTo(w * 0.87, h * 0.58)
        ..lineTo(w * 1.12, h + 24)
        ..lineTo(w * 0.6, h + 24)
        ..lineTo(w * 0.56, h * 0.5)
        ..close(),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    if (data.milestone >= 5) {
      canvas.drawPath(
        mountain,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = data.gold.withValues(alpha: 0.85),
      );
    }
    // The gate at the summit.
    final base = Offset(w * _peak.dx, h * _peak.dy);
    final u = _unit(size);
    canvas
      ..drawPath(
        archPath(base, u * 0.11, u * 0.15),
        Paint()..color = const Color(0xFFEADFC6),
      )
      ..drawPath(
        archPath(base, u * 0.062, u * 0.1),
        Paint()
          ..color = data.milestone >= 2 ? data.gold : const Color(0xFF23264A),
      );
    if (data.milestone >= 2) {
      // The great gate halfway up.
      final foot = Offset(w * 0.5, h * 0.565);
      final stone = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * 0.018
        ..color = const Color(0xFFD8C9A8).withValues(alpha: 0.85);
      canvas
        ..drawPath(archPath(foot, u * 0.22, u * 0.24), stone)
        ..drawPath(
          starPath(foot - Offset(0, u * 0.27), u * 0.035, 8),
          Paint()..color = data.gold,
        );
    }
  }

  @override
  void paintNear(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final rock = Paint()..color = const Color(0xFF080A18);
    canvas
      ..drawPath(
        Path()
          ..moveTo(-24, h - h * 0.07)
          ..lineTo(w * 0.04, h - h * 0.05)
          ..lineTo(w * 0.16, h + 24)
          ..lineTo(-24, h + 24)
          ..close(),
        rock,
      )
      ..drawPath(
        Path()
          ..moveTo(w + 24, h - h * 0.11)
          ..lineTo(w * 0.94, h - h * 0.06)
          ..lineTo(w * 0.82, h + 24)
          ..lineTo(w + 24, h + 24)
          ..close(),
        rock,
      );
  }

  @override
  void paintTrail(
    Canvas canvas,
    Size size,
    SceneData data,
    List<StationState> states,
    List<double> glow,
  ) {
    final u = _unit(size);
    final path = trail(size);
    final stair = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = u * 0.04
      ..color = const Color(0xFFD8C9A8).withValues(alpha: 0.3);
    canvas.drawPath(path, stair);
    final metric = path.computeMetrics().first;
    if (data.lit > 1) {
      canvas.drawPath(
        metric.extractPath(
          0,
          metric.length * (data.lit - 1) / (kStationCount - 1) * glow.first,
        ),
        stair..color = data.gold.withValues(alpha: 0.6),
      );
    }
    final points = stations(size);
    for (var i = 0; i < points.length; i++) {
      final c = points[i];
      final state = states[i];
      final g = glow[i];
      // Gates get smaller with height: they are further away.
      final s = u * (0.066 - 0.022 * i / kStationCount);
      final base = c + Offset(0, s * 0.5);
      if (g > 0) glowAt(canvas, c, s * 1.7, data.gold, 0.55 * g);
      canvas.drawOval(
        Rect.fromCenter(center: base, width: s * 1.2, height: s * 0.26),
        Paint()..color = const Color(0xFF9C8F76),
      );
      canvas.drawPath(
        archPath(base, s * 0.78, s * 1.08),
        Paint()
          ..color = switch (state) {
            StationState.lit => Color.lerp(
              const Color(0xFF1A1D3D),
              const Color(0xFFFFE7A3),
              g,
            )!,
            StationState.next => const Color(0xFF8C7A4F),
            StationState.dim => const Color(0xFF1A1D3D),
          },
      );
      canvas.drawPath(
        archPath(base, s * 0.78, s * 1.08),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = state == StationState.dim ? 1.1 : 1.8
          ..color = state == StationState.dim
              ? const Color(0xFFAEB4DA)
              : const Color(0xFFFFF6DC),
      );
      if (data.milestone >= 3 && i % 5 == 4) {
        final lamp = base + Offset(s * 0.75, -s * 0.5);
        glowAt(canvas, lamp, s * 0.7, data.gold, 0.9);
        canvas.drawCircle(lamp, s * 0.12, Paint()..color = Colors.white);
      }
    }
  }

  @override
  void paintMotion(Canvas canvas, Size size, SceneData data, double t) {
    final w = size.width;
    final h = size.height;
    if (data.milestone >= 1) {
      // A sea of clouds below the climber, rolling past the mountain.
      for (var i = 0; i < 7; i++) {
        final x = w * (((i / 7 + t * (i.isEven ? 1 : -1)) % 1.0) * 1.5 - 0.25);
        final y = h * (0.66 + (i % 3) * 0.03);
        canvas
          ..save()
          ..translate(x, y)
          ..scale(2.4, 0.7);
        glowAt(
          canvas,
          Offset.zero,
          _unit(size) * 0.11,
          const Color(0xFFE9E4F5),
          0.34,
        );
        canvas.restore();
      }
    }
    paintParticles(canvas, [
      ...drift(
        Rect.fromLTRB(w * 0.2, h * 0.08, w * 0.8, h * 0.7),
        8 + data.milestone * 5,
        t,
        const Color(0xFFFFE9B0),
        radius: _unit(size) * 0.01,
        sway: w * 0.02,
        rise: 1,
      ),
    ]);
  }
}
