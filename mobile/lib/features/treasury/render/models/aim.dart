import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

/// GOALS_5: an open brass compass with a restless needle.
void compass(TreasureModel k) {
  final base = k.node(null, (0, -0.34, 0.12))..rx = 0.82;
  k.part(
    brass,
    lathe(const [
      (0, -0.24),
      (0.8, -0.24),
      (0.94, -0.1),
      (0.96, 0.08),
      (0.86, 0.1),
      (0.82, 0.02),
      (0, 0.02),
    ], 36),
    on: base,
  );
  k.part(
    matte(0xF4EAD2, glow: 0.12),
    cyl(0.83, 0.83, 0.02, (0, 0.03, 0), 36),
    on: base,
    bias: 0.3,
  );
  k.part(
    matte(0x1D5960),
    join([
      for (var i = 0; i < 16; i++)
        box(0.035, 0.012, i % 4 == 0 ? 0.18 : 0.09, (
          0,
          0.05,
          -0.68,
        )).ry(i / 16 * tau),
      for (var i = 0; i < 4; i++)
        slab(
          const [(-0.1, 0), (0, 0.55), (0.1, 0)],
          0.004,
        ).rx(-math.pi / 2).ry(i * math.pi / 2 + math.pi / 4).move(0, 0.05, 0),
    ]),
    on: base,
    bias: 0.5,
  );
  final needle = k.node(base, (0, 0.11, 0))
    ..animate = (n, t) =>
        n.ry = -0.7 + math.sin(t * 1.3) * 0.35 + math.sin(t * 3.7) * 0.08;
  Geo half() =>
      slab(const [(-0.12, 0), (0, 0.72), (0.12, 0)], 0.03).rx(-math.pi / 2);
  k.part(matte(0xE2432D, glow: 0.25), half(), on: needle, bias: 0.8);
  k.part(silver, half().ry(math.pi), on: needle, bias: 0.8);
  k.part(gold, ball(0.1, (0, 0.04, 0), 12, 8), on: needle, bias: 0.9);

  // The lid stands open behind: teal enamel with a gold star.
  final lid = k.node(null, (0, 0.36, -0.5))..rx = -0.18;
  k.part(
    brass,
    join([
      lathe(const [
        (0, -0.1),
        (0.8, -0.08),
        (0.93, 0.02),
        (0.93, 0.1),
        (0.84, 0.1),
        (0.8, 0.04),
        (0, 0.04),
      ], 36).rx(math.pi / 2),
      ring(0.14, 0.05, (0, 1.04, 0), 18, 6),
      cyl(0.07, 0.07, 0.16, (0, 0.93, 0), 10),
    ]),
    on: lid,
  );
  k.part(
    metal(0x1F8A86),
    cyl(0.81, 0.81, 0.02, (0, 0, 0), 36).rx(math.pi / 2).move(0, 0, 0.055),
    on: lid,
    bias: 0.3,
  );
  k.part(
    gold,
    slab(starOutline(8, 0.58, 0.21), 0.02).move(0, 0, 0.09),
    on: lid,
    bias: 0.6,
  );
  k
    ..glow((0, -0.1, -0.7), 1.4, 0x35C8B4, 0.45)
    ..dust(12, 1.25, 0xFFF0C4);
}

/// GOALS_20: an astrolabe of nested rings turning on a stand.
void astrolabe(TreasureModel k) {
  k.part(
    brass,
    lathe(const [
      (0, -1.45),
      (0.62, -1.45),
      (0.66, -1.34),
      (0.3, -1.24),
      (0.12, -1.1),
      (0.2, -0.98),
      (0.09, -0.88),
      (0.07, -0.72),
      (0, -0.72),
    ], 24),
  );
  final head = k.node(null, (0, 0.24, 0))..rz = -0.36;
  k.part(
    brass,
    join([
      ring(0.99, 0.09, (0, 0, 0), 48, 7),
      cyl(0.025, 0.025, 2.4, (0, 0, 0), 6),
      ball(0.09, (0, 1.2, 0), 10, 8),
      ball(0.09, (0, -1.02, 0), 10, 8),
    ]),
    on: head,
  );
  Node ringOf(
    double r,
    Look look,
    int ticks,
    void Function(Node, double) turn,
  ) {
    final g = k.node(head)..animate = turn;
    k.part(
      look,
      join([
        ring(r, 0.062, (0, 0, 0), 44, 6),
        for (var i = 0; i < ticks; i++)
          box(0.06, 0.15, 0.06, (0, r, 0)).rz(i / ticks * tau),
      ]),
      on: g,
    );
    return g;
  }

  ringOf(0.8, gold, 12, (n, t) {
    n
      ..rx = t * 0.45
      ..ry = 0.5;
  });
  ringOf(0.61, metal(0x3FB3A7), 8, (n, t) {
    n
      ..rx = 1.2
      ..ry = t * 0.65;
  });
  ringOf(0.43, silver, 0, (n, t) {
    n
      ..rx = t * -0.8
      ..ry = t * 0.35
      ..rz = 0.6;
  });
  k.part(gem(0x1FC7A6, 0xAEF7E4), ball(0.24, (0, 0, 0), 9, 6), on: head);
  k
    ..glow((0, 0.24, -0.3), 1.3, 0x2FD0B0, 0.45)
    ..dust(16, 1.35, 0xC8FFF0);
}

/// GOALS_ON_TIME_5: an hourglass whose golden sand really runs.
void hourglass(TreasureModel k) {
  final wood = metal(0x8A4B2A);
  for (final y in const [1.14, -1.14]) {
    k.part(wood, cyl(0.82, 0.82, 0.2, (0, y, 0), 8));
    k.part(
      gold,
      join([
        ring(
          0.8,
          0.045,
          (0, 0, 0),
          8,
          6,
        ).rx(math.pi / 2).ry(math.pi / 8).move(0, y + y.sign * 0.11, 0),
        ball(0.13, (0, y + y.sign * 0.17, 0), 12, 8),
      ]),
    );
  }
  k.part(
    gold,
    join([
      for (var i = 0; i < 3; i++)
        () {
          final a = i / 3 * tau + math.pi / 3;
          final x = math.sin(a) * 0.68, z = math.cos(a) * 0.68;
          return join([
            cyl(0.055, 0.055, 2.12, (x, 0, z), 8),
            ball(0.1, (x, 0.55, z), 10, 8),
            ball(0.1, (x, -0.55, z), 10, 8),
            ball(0.12, (x, 0, z), 10, 8),
          ]);
        }(),
    ]),
  );
  final sand = light(0xC87408, 0xFFD45A, glow: 1.05, flow: 7);
  final top = k.node(null, (0, 0.06, 0))
    ..animate = (n, t) {
      final s = 1.02 - (0.5 + 0.5 * math.sin(t * 0.25)) * 0.2;
      n
        ..sx = s
        ..sy = s
        ..sz = s;
    };
  k.part(
    sand,
    lathe(const [
      (0, 0),
      (0.06, 0.04),
      (0.17, 0.14),
      (0.39, 0.36),
      (0.48, 0.55),
      (0.3, 0.5),
      (0, 0.4),
    ], 18),
    on: top,
  );
  final pile = k.node(null, (0, -1.04, 0))
    ..animate = (n, t) => n.sy = 0.82 + (0.5 + 0.5 * math.sin(t * 0.25)) * 0.3;
  k.part(
    sand,
    lathe(const [
      (0, 0),
      (0.4, 0),
      (0.48, 0.12),
      (0.34, 0.24),
      (0.12, 0.46),
      (0, 0.54),
    ], 18),
    on: pile,
  );
  k.part(sand, cyl(0.022, 0.028, 0.92, (0, -0.43, 0), 6));
  for (var i = 0; i < 4; i++) {
    final grain = k.node()
      ..animate = (n, t) {
        final s = (t * 1.6 + i / 4) % 1;
        n
          ..x = math.sin(i * 2.1) * 0.08 * s
          ..y = -0.05 - s * 0.62
          ..z = math.cos(i * 3.3) * 0.08 * s;
      };
    k.part(sand, ball(0.045, (0, 0, 0), 6, 5), on: grain);
  }
  k.part(
    glass(0x9FE8FF, 0xFFFFFF, 0.14),
    lathe(const [
      (0.4, -1.05),
      (0.52, -0.86),
      (0.54, -0.64),
      (0.43, -0.4),
      (0.18, -0.17),
      (0.07, 0),
      (0.18, 0.17),
      (0.43, 0.4),
      (0.54, 0.64),
      (0.52, 0.86),
      (0.4, 1.05),
    ], 22),
    bias: 0.05,
  );
  k
    ..glow((0, -0.6, 0), 0.9, 0xFFA81F, 0.55)
    ..glow((0, 0.4, 0), 0.7, 0xFFB52E, 0.4)
    ..dust(14, 1.3, 0xFFE29A);
}
