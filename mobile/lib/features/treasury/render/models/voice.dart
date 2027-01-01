import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

/// FIRST_RECITATION: a sound wave frozen in glass.
void frozenWave(TreasureModel k) {
  const heights = [0.34, 0.8, 0.52, 1.28, 1.86, 1.06, 1.46, 0.62, 0.3];
  final shell = glass(0x2FD6E8, 0xBDF6FF, 0.46);
  final core = light(0x17B7D4, 0xD9FDFF, flow: 5);
  Geo capsule(double r, double len, int seg) {
    final s = math.max(len / 2 - r, 0.0);
    return lathe([
      for (var i = 0; i <= 5; i++)
        (
          math.cos(-math.pi / 2 + i / 5 * math.pi / 2) * r,
          -s + math.sin(-math.pi / 2 + i / 5 * math.pi / 2) * r,
        ),
      for (var i = 0; i <= 5; i++)
        (
          math.cos(i / 5 * math.pi / 2) * r,
          s + math.sin(i / 5 * math.pi / 2) * r,
        ),
    ], seg);
  }

  for (var i = 0; i < heights.length; i++) {
    final bar = k.node(null, ((i - 4) * 0.245, 0, 0))
      ..animate = (n, t) => n.sy = 1 + 0.11 * math.sin(t * 2.2 - i * 0.75);
    k.part(core, capsule(0.045, heights[i] - 0.1, 8), on: bar);
    k.part(shell, capsule(0.11, heights[i], 14), on: bar, bias: 0.05);
  }
  k.part(
    silver,
    join([
      cyl(0.02, 0.02, 2.3, (0, 0, 0), 6).rz(math.pi / 2),
      ball(0.06, (-1.17, 0, 0), 10, 8),
      ball(0.06, (1.17, 0, 0), 10, 8),
    ]),
  );
  k
    ..glow((0, 0, -0.3), 1.3, 0x1FB8D8, 0.5)
    ..dust(14, 1.25, 0xBDF6FF);
}

/// RECITATIONS_25: an echo coiled into a spiral of blue glass.
void echoSpiral(TreasureModel k) {
  P point(double s) {
    final a = s * math.pi * 4.4 + 0.6;
    final r = 0.1 + s * s * 0.72 + s * 0.22;
    return (math.cos(a) * r, math.sin(a) * r, 0);
  }

  final g = k.node()..animate = (n, t) => n.rz = math.sin(t * 0.55) * 0.16;
  k.part(
    light(0x2F66FF, 0xC9E8FF, flow: 3),
    join([
      for (var i = 1; i <= 16; i++)
        ball(0.02 + 0.09 * i / 16, point(i / 16), 10, 8),
    ]),
    on: g,
  );
  k.part(
    glass(0x3F7BFF, 0x9FD0FF, 0.42),
    tubeAlong(
      [for (var i = 0; i < 44; i++) point(i / 43)],
      0.19,
      seg: 90,
      side: 10,
      taper: (u) => 0.18 + 1.05 * u,
    ),
    on: g,
    bias: 0.05,
  );
  final end = point(1);
  k.part(
    gold,
    join([
      ring(0.24, 0.05, (0, 0, 0), 28, 7)
          .rx(math.pi / 2)
          .rz(math.atan2(end.$2, end.$1))
          .move(end.$1, end.$2, end.$3),
      ball(0.08, point(0), 10, 8),
    ]),
    on: g,
  );
  k
    ..glow((0, 0, -0.3), 1.3, 0x3A6CFF, 0.55)
    ..dust(14, 1.2, 0xC9E8FF);
}

/// RECITATIONS_100: a crystal bell of light, ringing in visible circles.
void crystalBell(TreasureModel k) {
  final swing = k.node(null, (0, 0.95, 0))
    ..animate = (n, t) => n.rz = math.sin(t * 1.6) * 0.1;
  final bell = k.node(swing, (0, -0.95, 0));
  const shell = [
    (0.92, -0.62),
    (0.82, -0.55),
    (0.68, -0.4),
    (0.57, -0.12),
    (0.52, 0.2),
    (0.45, 0.45),
    (0.3, 0.6),
    (0.0, 0.66),
  ];
  k.part(gem(0x6FB4FF, 0xDFF2FF), lathe(shell, 12), on: bell);
  k.part(
    gold,
    join([
      ring(0.92, 0.075, (0, 0, 0), 40, 8).rx(math.pi / 2).move(0, -0.62, 0),
      ring(0.555, 0.04, (0, 0, 0), 32, 6).rx(math.pi / 2).move(0, -0.02, 0),
      lathe(const [
        (0.3, 0.57),
        (0.26, 0.68),
        (0.12, 0.72),
        (0.09, 0.82),
        (0, 0.84),
      ], 20),
      ring(0.16, 0.05, (0, 0.95, 0), 24, 8),
    ]),
    on: bell,
  );
  final clapper = k.node(bell, (0, 0.55, 0))
    ..animate = (n, t) => n.rz = math.sin(t * 1.6 - 1.1) * 0.17;
  k.part(silver, cyl(0.02, 0.02, 0.85, (0, -0.42, 0), 6), on: clapper);
  k.part(
    light(0xFFC45A, 0xFFFFFF, glow: 1.5),
    ball(0.2, (0, -0.92, 0), 14, 10),
    on: clapper,
  );
  // Rings of sound below the mouth.
  for (var i = 0; i < 2; i++) {
    final wave = k.node()
      ..animate = (n, t) {
        final s = (t * 0.45 + i / 2) % 1;
        n
          ..y = -0.78 - s * 0.32
          ..sx = 0.6 + s * 0.7
          ..sz = 0.6 + s * 0.7;
      };
    k.part(
      light(0x6FC4FF, 0xFFFFFF),
      ring(1, 0.018, (0, 0, 0), 48, 4).rx(math.pi / 2),
      on: wave,
    );
  }
  k
    ..glow((0, -0.92, 0), 0.65, 0xFFD27A, 0.8, clapper)
    ..glow((0, -0.1, -0.5), 1.5, 0x7FB4FF, 0.55)
    ..dust(22, 1.35, 0xFFFFFF);
}
