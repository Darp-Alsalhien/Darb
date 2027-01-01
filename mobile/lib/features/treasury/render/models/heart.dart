import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

/// PERFECT_WEEK: seven pearls on a golden ring, one for every day.
void sevenPearls(TreasureModel k) {
  final g = k.node()..animate = (n, t) => n.ry = math.sin(t * 0.6) * 0.35;
  k.part(
    gold,
    join([
      ring(0.92, 0.05, (0, 0, 0), 56, 7),
      ring(0.92, 0.02, (0, 0, -0.12), 56, 5),
    ]),
    on: g,
  );
  const tints = [
    0xFFF1E6,
    0xFFD9E6,
    0xE4E0FF,
    0xD6F1FF,
    0xDCFBE8,
    0xFFF6CF,
    0xFFE1CC,
  ];
  for (var i = 0; i < 7; i++) {
    final a = math.pi / 2 - i / 7 * tau;
    final p = k.node(g, (math.cos(a) * 0.92, math.sin(a) * 0.92, 0))
      // One pearl after another swells, around the week.
      ..animate = (n, t) {
        final s = 1 + math.max(0.0, 1 - ((t * 1.6) % 7 - i).abs()) * 0.12;
        n
          ..sx = s
          ..sy = s
          ..sz = s;
      };
    k.part(pearl(tints[i]), ball(0.3, (0, 0, 0), 18, 12), on: p);
    k.part(gold, ring(0.32, 0.028, (0, 0, 0), 22, 5), on: p);
  }
  final heart = k.node(g)..animate = (n, t) => n.rz = -t * 0.4;
  k.part(gold, slab(starOutline(7, 0.48, 0.2), 0.14), on: heart);
  k.part(
    gem(0xA23CFF, 0xD9A6FF),
    ball(0.17, (0, 0, 0.08), 8, 6),
    on: heart,
    bias: 0.2,
  );
  k
    ..glow((0, 0, -0.5), 1.5, 0xC77DFF, 0.45)
    ..dust(16, 1.4, 0xFFE9FF);
}

/// COMEBACK: ribbons that dip low, cross, and sweep up around a new flame.
void risingRibbon(TreasureModel k) {
  final g = k.node()..animate = (n, t) => n.ry = math.sin(t * 0.7) * 0.5;
  P bezier(P a, P b, P c, P d, double t) {
    final m = 1 - t;
    double f(double a, double b, double c, double d) =>
        m * m * m * a + 3 * m * m * t * b + 3 * m * t * t * c + t * t * t * d;
    return (
      f(a.$1, b.$1, c.$1, d.$1),
      f(a.$2, b.$2, c.$2, d.$2),
      f(a.$3, b.$3, c.$3, d.$3),
    );
  }

  // A band along a curve: wide in the middle, pointed at both ends, twisting.
  Geo band(P a, P b, P c, P d, double width, double twist) => sheet(
    (u, v) {
      final at = bezier(a, b, c, d, u);
      final next = bezier(a, b, c, d, math.min(1, u + 0.01));
      final prev = bezier(a, b, c, d, math.max(0, u - 0.01));
      final tx = next.$1 - prev.$1, ty = next.$2 - prev.$2;
      final n = math.max(math.sqrt(tx * tx + ty * ty), 1e-6);
      final w =
          width *
          math.pow(math.sin(math.pi * (0.04 + u * 0.95)), 0.8) *
          (v - 0.5);
      final roll = u * twist;
      return (
        at.$1 - ty / n * w * math.cos(roll),
        at.$2 + tx / n * w * math.cos(roll),
        at.$3 + w * math.sin(roll),
      );
    },
    32,
    4,
  );
  final red = metal(0xFF3B2F, twoSided: true);
  final amber = metal(0xFF9A14, twoSided: true);
  final fire = light(0xFF8A00, 0xFFE58A, twoSided: true, flow: 2.5);
  for (final s in const [-1.0, 1.0]) {
    final wing = k.node(g)
      ..animate = (n, t) => n.ry = -s * 0.3 * math.sin(t * 1.7);
    k.part(
      red,
      band(
        (0, -0.55, 0),
        (1.5 * s, -0.75, 0.1),
        (1.55 * s, 0.35, -0.2),
        (1.2 * s, 1.25, 0),
        0.5,
        1.4 * s,
      ),
      on: wing,
    );
    k.part(
      amber,
      band(
        (0, -0.5, 0.08),
        (1.0 * s, -0.4, 0.2),
        (1.05 * s, 0.3, 0.1),
        (0.7 * s, 0.98, 0.05),
        0.34,
        -1.2 * s,
      ),
      on: wing,
      bias: 0.05,
    );
    k.part(
      fire,
      band(
        (0, -0.45, 0.16),
        (0.55 * s, -0.1, 0.3),
        (0.6 * s, 0.3, 0.2),
        (0.34 * s, 0.72, 0.1),
        0.2,
        s,
      ),
      on: wing,
      bias: 0.1,
    );
  }
  k.part(
    red,
    band(
      (0, -0.3, 0),
      (-0.7, -0.8, 0.2),
      (0.75, -0.95, -0.2),
      (-0.1, -1.45, 0),
      0.3,
      2.4,
    ),
    on: g,
  );
  k.part(
    fire,
    band(
      (0, -0.6, 0.1),
      (0.4, 0.05, 0.1),
      (-0.35, 0.45, 0.1),
      (0.04, 1.15, 0.1),
      0.34,
      2.2,
    ),
    on: g,
    bias: 0.15,
  );
  final flare = k.node(null, (0.04, 1.34, 0.1));
  k.part(
    light(0xFFD34D, 0xFFFFFF, glow: 1.6),
    ball(0.15, (0, 0, 0), 12, 9),
    on: flare,
  );
  k
    ..glow((0.04, 1.34, 0.1), 0.62, 0xFFB020, 0.9)
    ..glow((0, -0.1, -0.5), 1.5, 0xFF4A2A, 0.55)
    ..dust(24, 1.35, 0xFFD27A);
}

/// ACTIVE_WEEKS_8: a knot woven from two cords, with eight beads around it.
void wovenKnot(TreasureModel k) {
  final g = k.node()
    ..animate = (n, t) {
      n
        ..rz = t * 0.2
        ..ry = math.sin(t * 0.55) * 0.42
        ..rx = math.sin(t * 0.4) * 0.2;
    };
  k.part(metal(0x17B39A), torusKnot(0.78, 0.13, 130, 8, 2, 5), on: g);
  final inner = k.node(g)..rz = math.pi / 5;
  k.part(gold, torusKnot(0.6, 0.07, 110, 6, 2, 5), on: inner);
  k.part(
    pearl(0xFFF0D0),
    join([
      for (var i = 0; i < 8; i++)
        ball(
          0.1,
          (math.cos(i / 8 * tau) * 1.3, math.sin(i / 8 * tau) * 1.3, 0),
          10,
          8,
        ),
    ]),
    on: g,
  );
  k
    ..glow((0, 0, -0.6), 1.5, 0x1FE0B8, 0.45)
    ..dust(14, 1.45, 0xC4FFE9);
}
