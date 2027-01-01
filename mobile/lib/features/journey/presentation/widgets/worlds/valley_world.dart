import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';
import 'world_scene.dart';

/// Lantern Valley: a winding road of lanterns up to the mosque. Dawn grows
/// with progress.
///
/// 5 cypresses, 10 village windows, 15 second minaret, 20 dawn,
/// 25 sky lanterns, 30 sunrise.
class ValleyWorld extends WorldScene {
  const ValleyWorld();

  @override
  PathWorld get world => PathWorld.valley;

  @override
  List<Offset> get route => const [
    Offset(0.11, 0.915),
    Offset(0.34, 0.945),
    Offset(0.62, 0.935),
    Offset(0.86, 0.865),
    Offset(0.82, 0.765),
    Offset(0.55, 0.735),
    Offset(0.27, 0.730),
    Offset(0.11, 0.655),
    Offset(0.21, 0.565),
    Offset(0.46, 0.530),
    Offset(0.76, 0.545),
    Offset(0.90, 0.465),
    Offset(0.74, 0.385),
    Offset(0.47, 0.360),
    Offset(0.23, 0.365),
    Offset(0.17, 0.280),
    Offset(0.33, 0.235),
    Offset(0.52, 0.222),
  ];

  static const _night = Color(0xFF05141C);
  static const _teal = Color(0xFF0E4148);
  static const _deep = Color(0xFF072528);

  @override
  void paintFar(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final dawn = (data.milestone / 6).clamp(0.0, 1.0);
    paintSky(
      canvas,
      size,
      [
        Color.lerp(_night, const Color(0xFF2B3D6B), dawn)!,
        Color.lerp(_teal, const Color(0xFFC9735A), dawn * 0.75)!,
        _teal,
        _deep,
      ],
      const [0, 0.26, 0.46, 1],
    );
    paintStars(
      canvas,
      size,
      60 - data.milestone * 6,
      Colors.white.withValues(alpha: 0.7),
      height: 0.3,
    );
    if (data.milestone >= 4) {
      glowAt(canvas, Offset(w * 0.71, h * 0.24), w * 0.6, data.gold, 0.35);
    }
    if (data.milestone >= 6) {
      final sun = Offset(w * 0.71, h * 0.19);
      final ray = Paint()..color = data.gold.withValues(alpha: 0.13);
      for (var i = 0; i < 14; i++) {
        final a = i * math.pi / 7;
        canvas.drawPath(
          Path()
            ..moveTo(sun.dx, sun.dy)
            ..lineTo(sun.dx + math.cos(a) * w, sun.dy + math.sin(a) * w)
            ..lineTo(
              sun.dx + math.cos(a + 0.16) * w,
              sun.dy + math.sin(a + 0.16) * w,
            )
            ..close(),
          ray,
        );
      }
      canvas.drawCircle(
        sun,
        w * 0.13,
        Paint()..color = Color.lerp(data.gold, Colors.white, 0.35)!,
      );
    } else {
      final moon = Offset(w * 0.17, h * 0.11);
      glowAt(canvas, moon, w * 0.14, Colors.white, 0.22);
      canvas.drawCircle(
        moon,
        w * 0.032,
        Paint()..color = const Color(0xFFF4EFDD),
      );
    }
  }

  @override
  void paintMid(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    Path ridge(double y, double a, double b) => Path()
      ..moveTo(-24, h * y)
      ..quadraticBezierTo(w * 0.24, h * (y + a), w * 0.52, h * y)
      ..quadraticBezierTo(w * 0.80, h * (y + b), w + 24, h * (y - 0.03))
      ..lineTo(w + 24, h + 24)
      ..lineTo(-24, h + 24)
      ..close();
    canvas
      ..drawPath(
        ridge(0.25, -0.08, 0.05),
        Paint()..color = const Color(0xFF15494E),
      )
      ..drawPath(ridge(0.33, -0.06, 0.04), Paint()..color = _teal);
    _mosque(canvas, size, data);
    if (data.milestone >= 2) {
      final window = Paint()..color = data.gold.withValues(alpha: 0.9);
      final house = Paint()..color = _night;
      for (final (x, y) in const [
        (0.04, 0.44),
        (0.11, 0.455),
        (0.90, 0.64),
        (0.955, 0.625),
        (0.40, 0.45),
      ]) {
        final rect = Rect.fromLTWH(w * x, h * y, w * 0.05, w * 0.035);
        canvas
          ..drawPath(
            Path()
              ..moveTo(rect.left - w * 0.01, rect.top)
              ..lineTo(rect.center.dx, rect.top - w * 0.028)
              ..lineTo(rect.right + w * 0.01, rect.top)
              ..close(),
            house,
          )
          ..drawRect(rect, house)
          ..drawRect(
            Rect.fromCenter(
              center: rect.center,
              width: w * 0.012,
              height: w * 0.016,
            ),
            window,
          );
      }
    }
    if (data.milestone >= 1) {
      final tree = Paint()..color = const Color(0xFF062226);
      for (final (x, y, s) in const [
        (0.035, 0.80, 1.2),
        (0.95, 0.74, 1.0),
        (0.62, 0.64, 0.8),
        (0.70, 0.655, 1.0),
        (0.36, 0.64, 0.7),
        (0.55, 0.46, 0.6),
        (0.06, 0.53, 0.9),
        (0.44, 0.84, 0.9),
        (0.52, 0.83, 0.7),
      ]) {
        final base = Offset(w * x, h * y);
        final th = w * 0.11 * s;
        final half = th * 0.18;
        canvas
          ..drawRect(
            Rect.fromLTRB(
              base.dx - 1,
              base.dy - th * 0.15,
              base.dx + 1,
              base.dy,
            ),
            tree,
          )
          ..drawPath(
            Path()
              ..moveTo(base.dx, base.dy - th)
              ..cubicTo(
                base.dx + half * 1.5,
                base.dy - th * 0.55,
                base.dx + half,
                base.dy - th * 0.12,
                base.dx,
                base.dy - th * 0.1,
              )
              ..cubicTo(
                base.dx - half,
                base.dy - th * 0.12,
                base.dx - half * 1.5,
                base.dy - th * 0.55,
                base.dx,
                base.dy - th,
              )
              ..close(),
            tree,
          );
      }
    }
  }

  void _mosque(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final base = size.height * 0.215;
    final body = Paint()..color = const Color(0xFF04171A);
    final edge = Paint()
      ..color = data.gold.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final cx = w * 0.71;
    glowAt(canvas, Offset(cx, base - w * 0.09), w * 0.25, data.gold, 0.2);
    final hall = Rect.fromLTRB(
      cx - w * 0.09,
      base - w * 0.07,
      cx + w * 0.09,
      base,
    );
    Path tower(double x) => Path()
      ..moveTo(x - w * 0.015, base)
      ..lineTo(x - w * 0.015, base - w * 0.19)
      ..lineTo(x, base - w * 0.235)
      ..lineTo(x + w * 0.015, base - w * 0.19)
      ..lineTo(x + w * 0.015, base)
      ..close();
    for (final shape in [
      Path()..addRect(hall),
      archPath(Offset(cx, hall.top + 1), w * 0.13, w * 0.11),
      tower(cx + w * 0.125),
      if (data.milestone >= 3) tower(cx - w * 0.125),
    ]) {
      canvas
        ..drawPath(shape, body)
        ..drawPath(shape, edge);
    }
    final door = Paint()..color = data.gold;
    canvas.drawPath(archPath(Offset(cx, base), w * 0.036, w * 0.048), door);
    if (data.milestone >= 3) {
      for (final dx in const [-0.058, 0.058]) {
        canvas.drawPath(
          archPath(Offset(cx + w * dx, base - w * 0.02), w * 0.018, w * 0.03),
          door,
        );
      }
    }
  }

  @override
  void paintNear(Canvas canvas, Size size, SceneData data) {
    final w = size.width;
    final h = size.height;
    final grass = Paint()
      ..color = const Color(0xFF03181A)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    final random = math.Random(11);
    for (var i = 0; i < 90; i++) {
      final x = -12 + random.nextDouble() * (w + 24);
      final edge = (x / w - 0.5).abs() * 2;
      final tall = 6 + random.nextDouble() * 10 + edge * edge * 18;
      canvas.drawPath(
        Path()
          ..moveTo(x, h + 12)
          ..quadraticBezierTo(x + 2, h - tall * 0.5, x + 7, h - tall),
        grass,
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
    final path = trail(size);
    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.052
      ..color = const Color(0xFF9FD0C8).withValues(alpha: 0.14);
    canvas.drawPath(path, road);
    final metric = path.computeMetrics().first;
    if (data.lit > 1) {
      final reached =
          metric.length * (data.lit - 1) / (kStationCount - 1) * glow.first;
      canvas.drawPath(
        metric.extractPath(0, reached),
        road..color = data.gold.withValues(alpha: 0.34),
      );
    }
    final dash = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (var d = 0.0; d < metric.length; d += 11) {
      canvas.drawCircle(metric.getTangentForOffset(d)!.position, 0.9, dash);
    }
    final points = stations(size);
    final r = size.width * 0.022;
    for (var i = 0; i < points.length; i++) {
      _lantern(canvas, points[i], r, data.gold, states[i], glow[i]);
    }
  }

  void _lantern(
    Canvas canvas,
    Offset c,
    double r,
    Color gold,
    StationState state,
    double glow,
  ) {
    if (glow > 0) glowAt(canvas, c, r * 3.4, gold, 0.6 * glow);
    final shape = Path()
      ..moveTo(c.dx, c.dy - r * 1.35)
      ..lineTo(c.dx + r, c.dy - r * 0.65)
      ..lineTo(c.dx + r * 0.82, c.dy + r * 1.05)
      ..lineTo(c.dx - r * 0.82, c.dy + r * 1.05)
      ..lineTo(c.dx - r, c.dy - r * 0.65)
      ..close();
    final fill = switch (state) {
      StationState.lit => Color.lerp(_deep, gold, glow)!,
      StationState.next => Color.lerp(_deep, gold, 0.45)!,
      StationState.dim => _deep,
    };
    final edge = switch (state) {
      StationState.lit => Color.lerp(
        Colors.white54,
        Color.lerp(gold, Colors.white, 0.6),
        glow,
      )!,
      StationState.next => Colors.white,
      StationState.dim => Colors.white.withValues(alpha: 0.5),
    };
    canvas
      ..drawPath(shape, Paint()..color = fill)
      ..drawPath(
        shape,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = state == StationState.dim ? 1.1 : 1.6,
      );
    if (glow > 0) {
      canvas.drawCircle(
        c,
        r * 0.36,
        Paint()..color = Colors.white.withValues(alpha: 0.9 * glow),
      );
    }
  }

  @override
  void paintMotion(Canvas canvas, Size size, SceneData data, double t) {
    final w = size.width;
    final h = size.height;
    // Mist drifting across the valley, thinning as dawn comes.
    final mist = 0.10 - data.milestone * 0.01;
    for (var i = 0; i < 3; i++) {
      final x = w * (0.5 + 0.55 * math.sin(math.pi * 2 * (t + i / 3)));
      canvas.save();
      canvas.translate(x, h * (0.45 + 0.2 * i));
      canvas.scale(3.2, 0.5);
      glowAt(canvas, Offset.zero, w * 0.14, const Color(0xFFBFE3DC), mist);
      canvas.restore();
    }
    paintParticles(canvas, [
      // Fireflies: more of them the further the student has come.
      ...drift(
        Rect.fromLTRB(0, h * 0.35, w, h * 0.98),
        12 + data.milestone * 5,
        t,
        const Color(0xFFFFF0A8),
        radius: w * 0.011,
        sway: w * 0.03,
      ),
      if (data.milestone >= 5)
        ...drift(
          Rect.fromLTRB(w * 0.05, 0, w * 0.55, h * 0.3),
          9,
          t,
          const Color(0xFFFFC56B),
          seed: 21,
          radius: w * 0.022,
          rise: 1,
        ),
    ]);
  }
}
