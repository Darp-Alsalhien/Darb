import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

void _flame(TreasureModel k, Node at, double size) {
  const outer = [
    (0.0, -0.42),
    (0.22, -0.34),
    (0.32, -0.14),
    (0.27, 0.08),
    (0.13, 0.3),
    (0.04, 0.5),
    (0.0, 0.66),
  ];
  List<(double, double)> scaled(double f) => [
    for (final (x, y) in outer) (x * f * size, (y + (1 - f) * -0.2) * size),
  ];
  final flame = k.node(at)
    ..animate = (n, t) {
      n
        ..sx = 1 + 0.06 * math.sin(t * 9.1)
        ..sy = 1 + 0.1 * math.sin(t * 6.7) + 0.05 * math.sin(t * 13)
        ..rz = 0.07 * math.sin(t * 4.3);
    };
  k.part(light(0xFF3B0A, 0xFF9D1F, flow: 4), lathe(scaled(1), 16), on: flame);
  k.part(
    light(0xFFC23A, 0xFFF3C4, glow: 1.5, flow: 5),
    lathe(scaled(0.6), 14).move(0, 0, 0.2 * size),
    on: flame,
    bias: 0.4,
  );
}

/// STREAK_7: an ember kept alive in a round brass cage.
void emberCage(TreasureModel k) {
  final cage = k.node()..animate = (n, t) => n.ry = t * 0.35;
  const curve = [
    (0.3, -0.78),
    (0.8, -0.45),
    (0.96, 0.02),
    (0.78, 0.5),
    (0.34, 0.8),
    (0.1, 0.96),
  ];
  k.part(
    brass,
    join([
      for (var i = 0; i < 6; i++)
        tubeAlong(
          [
            for (final (r, y) in curve)
              (
                math.cos(i / 6 * tau + 0.26) * r,
                y,
                math.sin(i / 6 * tau + 0.26) * r,
              ),
          ],
          0.048,
          seg: 22,
          side: 6,
        ),
    ]),
    on: cage,
  );
  k.part(
    brass,
    join([
      lathe(const [
        (0, -1.04),
        (0.5, -1.0),
        (0.54, -0.9),
        (0.36, -0.82),
        (0.28, -0.74),
        (0, -0.74),
      ], 24),
      lathe(const [
        (0, 0.9),
        (0.2, 0.94),
        (0.12, 1.05),
        (0.04, 1.1),
        (0.03, 1.26),
        (0, 1.3),
      ], 14),
      ring(0.965, 0.042, (0, 0, 0), 44, 7).rx(math.pi / 2),
      for (var i = 0; i < 3; i++)
        ball(
          0.1,
          (
            math.cos(i / 3 * tau + 1.57) * 0.42,
            -1.08,
            math.sin(i / 3 * tau + 1.57) * 0.42,
          ),
          10,
          8,
        ),
    ]),
  );
  k.part(
    light(0x7A0E02, 0xFF8A1E, glow: 1.3, flow: 6),
    ball(0.36, (0, 0, 0), 9, 6).scale(1.2, 0.8, 1.1),
    on: k.node(null, (0, -0.45, 0)),
  );
  _flame(k, k.node(null, (0, 0.02, 0)), 1.05);
  k
    ..glow((0, -0.15, -0.1), 1.3, 0xFF6A14, 0.7)
    ..dust(18, 0.95, 0xFFB347);
}

/// STREAK_30: a tall six-sided lantern swinging from its ring.
void lantern(TreasureModel k) {
  final swing = k.node(null, (0, 1.42, 0))
    ..animate = (n, t) => n.rz = math.sin(t * 1.25) * 0.09;
  final g = k.node(swing, (0, -1.42, 0))
    ..animate = (n, t) {
      n
        ..ry = 0.26 + math.sin(t * 0.5) * 0.35
        ..sx = 1.16
        ..sz = 1.16;
    };
  k.part(
    gold,
    join([
      lathe(const [
        (0.66, 0.46),
        (0.7, 0.54),
        (0.5, 0.62),
        (0.52, 0.76),
        (0.4, 0.94),
        (0.18, 1.04),
        (0.08, 1.14),
        (0.07, 1.2),
        (0, 1.2),
      ], 6),
      lathe(const [
        (0, -1.3),
        (0.46, -1.3),
        (0.5, -1.18),
        (0.26, -1.08),
        (0.22, -0.98),
        (0.46, -0.9),
        (0.5, -0.8),
        (0, -0.8),
      ], 6),
      ring(0.17, 0.05, (0, 1.36, 0), 20, 7),
      for (var i = 0; i < 6; i++)
        () {
          final x = math.sin(i / 6 * tau), z = math.cos(i / 6 * tau);
          return tubeAlong(
            [
              (x * 0.48, -0.82, z * 0.48),
              (x * 0.54, -0.4, z * 0.54),
              (x * 0.66, 0.46, z * 0.66),
            ],
            0.045,
            seg: 8,
            side: 6,
          );
        }(),
      cyl(0.1, 0.16, 0.16, (0, -0.72, 0), 10),
    ]),
    on: g,
  );
  k.part(
    glass(0xFF9A1F, 0xFFE3A1, 0.3),
    lathe(const [(0.47, -0.8), (0.53, -0.4), (0.64, 0.46)], 6),
    on: g,
    bias: 0.02,
  );
  _flame(k, k.node(g, (0, -0.3, 0)), 0.85);
  k
    ..glow((0, -0.2, 0), 1.2, 0xFFA526, 0.7, g)
    ..dust(14, 1.2, 0xFFD27A);
}

/// STREAK_100: a small sun wearing two turning rings.
void smallSun(TreasureModel k) {
  k.part(
    light(0xFF6200, 0xFFE36B, glow: 1.3, flow: 4.5),
    ball(0.7, (0, 0, 0), 26, 18),
  );
  final rays = k.node()
    ..animate = (n, t) {
      n
        ..rz = -t * 0.22
        ..sx = 1 + 0.045 * math.sin(t * 2.6)
        ..sy = 1 + 0.045 * math.sin(t * 2.6);
    };
  Geo tongue(double angle, double length, double width) => sheet(
    (u, v) {
      final r = 0.64 + u * length;
      final a = angle + u * u * 0.95;
      final w = (v - 0.5) * width * (1 - u) / r;
      return (math.cos(a + w) * r, math.sin(a + w) * r, 0.05 * math.sin(u * 5));
    },
    10,
    3,
  );
  k.part(
    light(0xFF5A00, 0xFFC232, twoSided: true),
    join([for (var i = 0; i < 9; i++) tongue(i / 9 * tau, 0.66, 0.7)]),
    on: rays,
  );
  k.part(
    light(0xFFC22A, 0xFFF6C0, glow: 1.35, twoSided: true),
    join([for (var i = 0; i < 9; i++) tongue(i / 9 * tau + 0.35, 0.38, 0.42)]),
    on: rays,
    bias: 0.05,
  );
  void hoop(double radius, int colour, int beads, double roll, double speed) {
    final tilt = k.node()
      ..animate = (n, t) {
        n
          ..rx = 0.98 + 0.14 * math.sin(t * speed)
          ..rz = roll;
      };
    final spin = k.node(tilt)..animate = (n, t) => n.rz = t * speed;
    k.part(metal(colour), ring(radius, 0.05, (0, 0, 0), 56, 7), on: spin);
    k.part(
      light(0xFFD66B, 0xFFFFFF, glow: 1.5),
      join([
        for (var i = 0; i < beads; i++)
          ball(
            0.085,
            (
              math.cos(i / beads * tau + 0.6) * radius,
              math.sin(i / beads * tau + 0.6) * radius,
              0,
            ),
            10,
            8,
          ),
      ]),
      on: spin,
    );
  }

  hoop(1.24, 0xFFD477, 2, -0.55, 0.8);
  hoop(1.45, 0xFF9A62, 3, 0.6, -0.55);
  k
    ..glow((0, 0, -0.2), 1.7, 0xFF8A12, 0.85)
    ..glow((0, 0, -0.4), 1.9, 0xFFC85A, 0.4, null, true)
    ..dust(30, 1.5, 0xFFF0B0);
}
