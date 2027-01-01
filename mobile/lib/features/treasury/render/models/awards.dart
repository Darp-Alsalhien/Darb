import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

/// AWARD_MEMORIZATION: a treasure chest, open, with what was kept shining out.
void keptChest(TreasureModel k) {
  final chest = k.node()..ry = 0.5;
  final wood = metal(0xA3263F);
  k.part(wood, box(1.9, 0.86, 1.1, (0, -0.62, 0)), on: chest);
  k.part(
    gold,
    join([
      for (final x in const [-0.5, 0.5]) box(0.12, 0.92, 1.16, (x, -0.62, 0)),
      for (final x in const [-0.93, 0.93])
        for (final z in const [-0.53, 0.53])
          box(0.14, 0.92, 0.14, (x, -0.62, z)),
      for (final z in const [-0.56, 0.56]) ...[
        box(1.98, 0.11, 0.07, (0, -0.19, z)),
        box(1.98, 0.11, 0.07, (0, -1.06, z)),
      ],
      for (final x in const [-0.96, 0.96])
        ring(0.2, 0.04, (0, 0, 0), 18, 6).ry(math.pi / 2).move(x, -0.56, 0),
      slab(const [
        (-0.17, -0.1),
        (0, -0.26),
        (0.17, -0.1),
        (0.17, 0.12),
        (-0.17, 0.12),
      ], 0.06).move(0, -0.36, 0.6),
    ]),
    on: chest,
    bias: 0.08,
  );
  final lid = k.node(chest, (0, -0.16, -0.55))
    ..animate = (n, t) => n.rx = -1.3 - 0.08 * math.sin(t * 1.2);
  Geo arc(double width, double x, double grow) => slab([
    for (var i = 0; i <= 12; i++)
      (math.cos(i / 12 * math.pi) * 0.55, math.sin(i / 12 * math.pi) * 0.55),
  ], width).ry(math.pi / 2).scale(1, grow, grow).move(x, 0, 0.55);
  k.part(wood, arc(1.88, 0, 1), on: lid);
  k.part(
    gold,
    join([
      arc(0.12, -0.5, 1.06),
      arc(0.12, 0.5, 1.06),
      for (final x in const [-0.95, 0.95]) box(0.1, 0.09, 1.16, (x, 0, 0.55)),
    ]),
    on: lid,
    bias: 0.05,
  );
  k.part(
    gold,
    join([
      for (var i = 0; i < 24; i++)
        () {
          final x = math.sin(i * 7.3) * 0.72;
          return cyl(0.16, 0.16, 0.05, (0, 0, 0), 9)
              .rx(math.sin(i * 3.1) * 0.6)
              .rz(math.cos(i * 5.7) * 0.6)
              .move(
                x,
                -0.14 + 0.12 * (1 - x.abs()) + math.sin(i) * 0.05,
                math.cos(i * 4.9) * 0.34,
              );
        }(),
    ]),
    on: chest,
    bias: 0.2,
  );
  var i = 0;
  for (final (x, y, z, c, c2) in const [
    (-0.45, 0.02, 0.18, 0x2FD6E8, 0xBDF6FF),
    (0.1, 0.13, 0.08, 0xFF3D86, 0xFFC2DA),
    (0.52, 0.02, 0.2, 0x4BE36A, 0xD5FFB0),
  ]) {
    final at = i++;
    final jewel = k.node(chest, (x, y + 0.1, z))
      ..animate = (n, t) {
        n
          ..y = y + 0.12 + 0.07 * math.sin(t * 1.7 + at * 2)
          ..ry = t * 0.8 + at;
      };
    k.part(
      gem(c, c2),
      ball(0.2, (0, 0, 0), 7, 4).scale(1, 1.2, 1),
      on: jewel,
      bias: 0.4,
    );
  }
  k
    ..glow((0, 0.12, 0.3), 1.15, 0xFFC845, 0.65, chest)
    ..glow((0, 0.2, -0.2), 1.6, 0xFFDD77, 0.45, chest, true)
    ..dust(26, 1.35, 0xFFF0A8);
}

/// AWARD_ATTENDANCE: a sundial that has seen every day.
void sundial(TreasureModel k) {
  final stone = matte(0xECE2D0, c2: 0xA9927A);
  final dial = k.node(null, (0, -0.1, 0));
  k.part(
    stone,
    lathe(const [
      (0, -1.0),
      (0.62, -1.0),
      (0.62, -0.88),
      (0.3, -0.76),
      (0.28, -0.3),
      (0, -0.3),
    ], 8),
  );
  k.part(stone, cyl(1.42, 1.3, 0.2, (0, -0.12, 0), 32), on: dial);
  k.part(
    gold,
    join([
      ring(1.42, 0.075, (0, 0, 0), 52, 7).rx(math.pi / 2),
      ring(0.94, 0.03, (0, 0, 0), 40, 5).rx(math.pi / 2),
    ]),
    on: dial,
    bias: 0.1,
  );
  k.part(
    metal(0x1F6F8A),
    cyl(0.9, 0.9, 0.02, (0, -0.015, 0), 36),
    on: dial,
    bias: 0.3,
  );
  k.part(
    metal(0x1F6F8A),
    join([
      for (var i = 0; i < 12; i++)
        box(0.08, 0.03, i % 3 != 0 ? 0.18 : 0.3, (0, 0, 1.17)).ry(i / 12 * tau),
    ]),
    on: dial,
    bias: 0.5,
  );
  k.part(
    gold,
    join([
      slab(const [
        (-0.75, 0),
        (0.62, 0),
        (0.62, 1.34),
        (0.45, 1.1),
      ], 0.1).ry(0.5),
      ball(0.12, (0.54, 1.4, -0.34), 12, 8),
    ]),
    on: dial,
    bias: 0.7,
  );
  final sun = k.node()
    ..animate = (n, t) => n.ry = math.pi * 0.85 + math.sin(t * 0.35) * 0.55;
  final orb = k.node(sun, (1.35, 0.9, 0));
  k.part(
    light(0xFFA312, 0xFFF1AE, glow: 1.5),
    ball(0.18, (0, 0, 0), 12, 9),
    on: orb,
  );
  k
    ..glow((0, 0, 0), 0.62, 0xFFC23A, 0.9, orb)
    ..glow((0, 0, -0.8), 1.5, 0x5FB4FF, 0.3)
    ..dust(12, 1.4, 0xFFF0C4);
}

/// AWARD_RECITATION: a two-tier fountain pouring light.
void fountain(TreasureModel k) {
  final marble = matte(0xF4F0EA, c2: 0x9FB8C8, glow: 0.04);
  k.part(
    marble,
    lathe(const [
      (0, -1.25),
      (0.5, -1.25),
      (0.34, -1.12),
      (0.2, -0.95),
      (0.44, -0.86),
      (1.12, -0.66),
      (1.2, -0.52),
      (1.06, -0.52),
      (0.9, -0.62),
      (0, -0.66),
    ], 16),
  );
  k.part(
    marble,
    lathe(const [
      (0, -0.66),
      (0.17, -0.6),
      (0.1, -0.3),
      (0.14, 0.02),
      (0.62, 0.2),
      (0.68, 0.32),
      (0.56, 0.32),
      (0.4, 0.24),
      (0, 0.22),
    ], 16),
  );
  k.part(
    gold,
    join([
      ring(1.13, 0.055, (0, 0, 0), 16, 6).rx(math.pi / 2).move(0, -0.52, 0),
      ring(0.62, 0.045, (0, 0, 0), 16, 6).rx(math.pi / 2).move(0, 0.32, 0),
      cyl(0.05, 0.08, 0.34, (0, 0.4, 0), 8),
      ball(0.11, (0, 0.6, 0), 10, 8),
    ]),
    bias: 0.1,
  );
  final water = light(0x0F8FD0, 0xBFF9FF, glow: 1.1, flow: 5);
  k.part(water, cyl(0.98, 0.98, 0.03, (0, -0.57, 0), 24), bias: 0.2);
  k.part(water, cyl(0.52, 0.52, 0.03, (0, 0.28, 0), 20), bias: 0.2);
  k.part(water, cyl(0.035, 0.05, 0.7, (0, 0.98, 0), 6));
  final arcs = <(double, double, double, double)>[
    for (var i = 0; i < 6; i++) ...[
      (i / 6 * tau + 0.2, 0.0, 1.3, 0.74),
      (i / 6 * tau + 0.72, 0.66, 0.34, 0.4),
    ],
  ];
  P point((double, double, double, double) arc, double s) {
    final (a, from, height, out) = arc;
    final r = from + out * s;
    final y =
        height + (from > 0 ? 0.1 : 0.3) * s - (from > 0 ? 0.96 : 1.28) * s * s;
    return (math.sin(a) * r, y, math.cos(a) * r);
  }

  k.part(
    glass(0x6FE0FF, 0xFFFFFF, 0.6),
    join([
      for (final arc in arcs)
        tubeAlong(
          [for (var i = 0; i < 8; i++) point(arc, i / 7)],
          0.024,
          seg: 10,
          side: 4,
        ),
    ]),
  );
  for (var i = 0; i < arcs.length; i++) {
    final drop = k.node()
      ..animate = (n, t) {
        final p = point(arcs[i], (t * 0.8 + i * 0.37) % 1);
        n
          ..x = p.$1
          ..y = p.$2
          ..z = p.$3;
      };
    k.part(
      light(0x8FE8FF, 0xFFFFFF, glow: 1.6),
      ball(0.055, (0, 0, 0), 6, 5),
      on: drop,
    );
  }
  k
    ..glow((0, 1.35, 0), 0.55, 0x8FE8FF, 0.8)
    ..glow((0, 0, -0.8), 1.6, 0x2AA8FF, 0.4)
    ..dust(20, 1.3, 0xDFFCFF);
}

/// AWARD_COMPETITION: a golden cup with two handles and a star above it.
void championCup(TreasureModel k) {
  final cup = k.node()..animate = (n, t) => n.ry = math.sin(t * 0.7) * 0.5;
  k.part(
    gold,
    join([
      lathe(const [
        (0, -0.52),
        (0.12, -0.5),
        (0.34, -0.3),
        (0.62, 0.02),
        (0.74, 0.46),
        (0.84, 0.82),
        (0.76, 0.84),
        (0.66, 0.48),
        (0, 0.3),
      ], 32),
      lathe(const [
        (0, -1.0),
        (0.36, -0.98),
        (0.14, -0.86),
        (0.09, -0.66),
        (0.17, -0.56),
        (0, -0.52),
      ], 20),
      for (final s in const [1.0, -1.0])
        tubeAlong(
          [
            (0.66 * s, 0.66, 0),
            (1.08 * s, 0.7, 0),
            (1.14 * s, 0.34, 0),
            (0.86 * s, 0.02, 0),
            (0.46 * s, -0.14, 0),
          ],
          0.075,
          seg: 22,
          side: 7,
        ),
      ring(
        0.56,
        0.045,
        (0, 0, 0),
        8,
        6,
      ).rx(math.pi / 2).ry(math.pi / 8).move(0, -1.34, 0),
    ]),
    on: cup,
  );
  k.part(
    metal(0x2F4FD0),
    join([
      lathe(const [(0.66, 0.12), (0.73, 0.34), (0.775, 0.54)], 32),
      cyl(0.46, 0.54, 0.34, (0, -1.17, 0), 8),
    ]),
    on: cup,
    bias: 0.05,
  );
  final star = k.node(null, (0, 1.36, 0))
    ..animate = (n, t) {
      n
        ..ry = t * 1.3
        ..y = 1.36 + 0.07 * math.sin(t * 2);
    };
  k.part(
    light(0xFFB52E, 0xFFF3B0, glow: 1.45),
    slab(starOutline(5, 0.42, 0.19), 0.14),
    on: star,
  );
  k
    ..glow((0, 1.36, -0.1), 0.8, 0xFFC23A, 0.75)
    ..glow((0, 0.1, -0.8), 1.7, 0x4A6CFF, 0.45)
    ..dust(20, 1.4, 0xFFF0A8);
}

/// AWARD_MILESTONE: a crystal summit with a pennant planted on top.
void summitFlag(TreasureModel k) {
  Geo peak(double r, double h, double x, double z) =>
      cone(r, h, 5).move(x, -1.15 + h / 2, z);
  k.part(
    gem(0x3F1FB4, 0x4A2FBE),
    join([
      peak(0.82, 1.66, 0, 0),
      peak(0.5, 0.92, -0.68, 0.14),
      peak(0.46, 0.7, 0.72, 0.22),
    ]),
  );
  k.part(
    matte(0xF4F1FF, glow: 0.06),
    cone(0.2, 0.4, 5).scale(1.05, 1, 1.05).move(0, 0.32, 0),
    bias: 0.1,
  );
  k.part(
    gold,
    join([
      ring(1.12, 0.065, (0, 0, 0), 40, 7).rx(math.pi / 2).move(0, -1.18, 0),
      cyl(0.04, 0.04, 1.06, (0, 1.02, 0), 7),
      ball(0.09, (0, 1.58, 0), 10, 8),
    ]),
  );
  final flag = k.node(null, (0.03, 1.27, 0))
    ..animate = (n, t) {
      n
        ..ry = math.sin(t * 2.1) * 0.24
        ..sy = 1 + 0.05 * math.sin(t * 5.3);
    };
  k.part(
    metal(0xFF5A3C, twoSided: true),
    sheet(
      (u, v) => (
        u * 0.95,
        (v - 0.5) * 0.52 * (1 - u * 0.75),
        math.sin(u * 7) * 0.09 * u,
      ),
      14,
      4,
    ),
    on: flag,
  );
  k
    ..glow((0, 0.45, 0.4), 0.3, 0xFFFFFF, 0.3)
    ..glow((0, -0.2, -0.8), 1.6, 0x8B6CFF, 0.5)
    ..dust(18, 1.35, 0xE9DDFF);
}

/// A code this app does not know: a plain keepsake box tied with a bow.
void keepsake(TreasureModel k) {
  final g = k.node()..animate = (n, t) => n.ry = 0.6 + math.sin(t * 0.6) * 0.3;
  final body = matte(0x6E7F8C, c2: 0x3A4752);
  k.part(body, box(1.5, 1.1, 1.5, (0, -0.35, 0)), on: g);
  k.part(
    matte(0x8496A4, c2: 0x546573),
    box(1.62, 0.3, 1.62, (0, 0.36, 0)),
    on: g,
  );
  // Ribbons lie on the faces, drawn a touch nearer so they stay on top. They
  // are flat, so those on faces turned away are left out.
  Geo band(double y0, double y1, double z) =>
      Geo()..quad((-0.11, y0, z), (0.11, y0, z), (0.11, y1, z), (-0.11, y1, z));
  k.part(
    silver,
    join([
      for (var i = 0; i < 4; i++) ...[
        band(-0.9, 0.2, 0.756).ry(i * math.pi / 2),
        band(0.21, 0.51, 0.816).ry(i * math.pi / 2),
      ],
    ]),
    on: g,
    bias: 1.2,
  );
  Geo strip(double x, double z) =>
      Geo()
        ..quad((-x, 0.515, z), (x, 0.515, z), (x, 0.515, -z), (-x, 0.515, -z));
  k.part(
    silver,
    join([strip(0.11, 0.81), strip(0.81, 0.11)]),
    on: g,
    bias: 1.6,
  );
  k.part(
    silver,
    join([
      ring(0.24, 0.075, (-0.22, 0.74, 0), 24, 7),
      ring(0.24, 0.075, (0.22, 0.74, 0), 24, 7),
    ]),
    on: g,
    bias: 1.8,
  );
  k
    ..glow((0, 0, -0.8), 1.5, 0x9FC8E0, 0.4)
    ..dust(10, 1.3, 0xE6F4FF);
}
