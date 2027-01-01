import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

List<(double, double)> _onion(double r, double h) => [
  (r * 0.86, 0),
  (r * 1.02, h * 0.16),
  (r, h * 0.34),
  (r * 0.82, h * 0.54),
  (r * 0.5, h * 0.7),
  (r * 0.2, h * 0.83),
  (r * 0.07, h * 0.93),
  (0, h),
];

/// JUZ_1: a seed of light, just opening, floating above its cradle.
void lightSeed(TreasureModel k) {
  final seed = k.node()..animate = (n, t) => n.y = 0.07 * math.sin(t * 1.3);
  k.part(
    light(0x9FDC2A, 0xFFF7B0, glow: 1.25, flow: 3),
    lathe(const [
      (0, -0.55),
      (0.3, -0.48),
      (0.5, -0.24),
      (0.52, 0.04),
      (0.4, 0.34),
      (0.2, 0.62),
      (0.06, 0.86),
      (0, 0.98),
    ], 22),
    on: seed,
  );
  Geo husk() => sheet(
    (u, v) {
      final a = (v - 0.5) * 2.2;
      final r = 0.66 * math.sin(math.pi * (0.12 + u * 0.7)) * (1 - u * 0.12);
      return (math.sin(a) * r, -0.64 + u * 1.05, math.cos(a) * r);
    },
    9,
    10,
  );
  final shell = metal(0xB4742C, twoSided: true);
  final left = k.node(seed, (0, -0.6, 0))
    ..animate = (n, t) => n.rz = 0.2 + 0.06 * math.sin(t * 1.3);
  final right = k.node(seed, (0, -0.6, 0))
    ..animate = (n, t) => n.rz = -0.2 - 0.06 * math.sin(t * 1.3);
  k.part(shell, husk().ry(-math.pi / 2 - 0.25).move(0, 0.6, 0), on: left);
  k.part(shell, husk().ry(math.pi / 2 + 0.25).move(0, 0.6, 0), on: right);
  k.part(
    gold,
    join([
      ring(0.7, 0.045, (0, 0, 0), 40, 6).rx(math.pi / 2),
      ring(0.46, 0.035, (0, 0, 0), 32, 6).rx(math.pi / 2).move(0, -0.14, 0),
    ]),
    on: k.node(null, (0, -0.98, 0)),
  );
  final motes = k.node()..animate = (n, t) => n.ry = t * 0.8;
  k.part(
    light(0xFFF3A0, 0xFFFFFF, glow: 1.6),
    join([
      ball(0.07, (0.86, 0.2, 0), 8, 6),
      ball(0.05, (-0.8, -0.2, 0.2), 8, 6),
      ball(0.04, (0.1, 0.6, -0.84), 8, 6),
    ]),
    on: motes,
  );
  k
    ..glow((0, 0.1, 0.1), 1.25, 0xD9FF5A, 0.65, seed)
    ..dust(14, 1.15, 0xF1FFB0);
}

/// JUZ_5: a sprout of jade with two broad leaves in a clay pot.
void sprout(TreasureModel k) {
  k.part(
    matte(0xD2683A, c2: 0x8F3B22),
    lathe(const [
      (0, -1.25),
      (0.4, -1.25),
      (0.62, -0.66),
      (0.72, -0.62),
      (0.72, -0.48),
      (0.58, -0.46),
      (0.56, -0.56),
      (0, -0.56),
    ], 28),
  );
  k.part(
    gold,
    ring(0.67, 0.035, (0, 0, 0), 36, 6).rx(math.pi / 2).move(0, -0.66, 0),
  );
  k.part(
    matte(0x3A2416),
    ball(0.55, (0, 0, 0), 18, 8).scale(1, 0.2, 1).move(0, -0.54, 0),
  );
  Geo leaf(double length, double width, double curl) => sheet(
    (u, v) {
      final w = math.sin(math.pi * math.pow(u, 0.8)) * width * (v - 0.5);
      return (u * length, curl * u * u + (v - 0.5).abs() * width * 0.35, w);
    },
    12,
    6,
  );
  final jade = metal(0x35C95A, twoSided: true);
  final stem = k.node(null, (0, -0.52, 0))
    ..animate = (n, t) => n.rz = math.sin(t * 0.9) * 0.05;
  k.part(
    matte(0x49B552, glow: 0.1),
    tubeAlong(
      const [(0, 0, 0), (0.06, 0.4, 0), (-0.04, 0.85, 0), (0.02, 1.2, 0)],
      0.075,
      seg: 20,
      side: 7,
    ),
    on: stem,
  );
  final big = k.node(stem, (0, 0.72, 0))
    ..animate = (n, t) => n.rz = math.sin(t * 1.5) * 0.09;
  final other = k.node(stem, (0, 0.98, 0))
    ..animate = (n, t) => n.rz = -math.sin(t * 1.5 + 0.9) * 0.09;
  k.part(jade, leaf(1.18, 0.74, 0.3).rx(0.75).rz(0.16), on: big);
  k.part(jade, leaf(1.04, 0.64, 0.34).rx(0.75).rz(0.3).ry(math.pi), on: other);
  final vein = light(0x9DFF5A, 0xF4FFC0, glow: 0.9);
  k.part(
    vein,
    tubeAlong(
      const [(0, 0, 0), (0.55, 0.1, 0), (1.1, 0.29, 0)],
      0.022,
      seg: 10,
      side: 5,
    ).rx(0.75).rz(0.16),
    on: big,
    bias: 0.3,
  );
  k.part(
    vein,
    tubeAlong(
      const [(0, 0, 0), (0.5, 0.1, 0), (0.96, 0.32, 0)],
      0.022,
      seg: 10,
      side: 5,
    ).rx(0.75).rz(0.3).ry(math.pi),
    on: other,
    bias: 0.3,
  );
  k.part(
    light(0xFFD24A, 0xFFF6C0),
    lathe(const [(0, -0.08), (0.13, 0.02), (0.12, 0.14), (0, 0.34)], 14),
    on: k.node(stem, (0.02, 1.27, 0)),
  );
  k
    ..glow((0.02, 0.85, 0), 0.55, 0xFFE066, 0.7)
    ..glow((0, 0.1, -0.6), 1.45, 0x4BE36A, 0.4)
    ..dust(14, 1.3, 0xD5FFB0);
}

/// Points of a pointed arch from the left foot over the top to the right foot.
List<(double, double)> _arch(double half, double spring, double top) {
  final bend = top - (top - spring) * 0.35;
  (double, double) curve(
    (double, double) a,
    (double, double) c,
    (double, double) b,
    double t,
  ) => (
    (1 - t) * (1 - t) * a.$1 + 2 * (1 - t) * t * c.$1 + t * t * b.$1,
    (1 - t) * (1 - t) * a.$2 + 2 * (1 - t) * t * c.$2 + t * t * b.$2,
  );
  return [
    (-half, -1),
    for (var i = 0; i <= 8; i++)
      curve((-half, spring), (-half, bend), (0, top), i / 8),
    for (var i = 1; i <= 8; i++)
      curve((0, top), (half, bend), (half, spring), i / 8),
    (half, -1),
  ];
}

/// JUZ_10: a small gate with a pointed arch and light in the doorway.
void smallGate(TreasureModel k) {
  final stone = matte(0xF0C98A, c2: 0xB9713F);
  k.part(
    stone,
    join([
      slab([
        (-0.82, -1),
        (-0.82, 0.86),
        (0.82, 0.86),
        (0.82, -1),
        ..._arch(0.5, -0.14, 0.66).reversed,
      ], 0.36),
      box(2.1, 0.14, 0.62, (0, -1.08, 0)),
      box(2.36, 0.12, 0.8, (0, -1.2, 0)),
      for (var i = -2; i <= 2; i++)
        slab(const [
          (-0.12, 0),
          (0.12, 0),
          (0.12, 0.14),
          (0, 0.26),
          (-0.12, 0.14),
        ], 0.3).move(i * 0.36, 0.86, 0),
    ]),
  );
  for (final x in const [-1.0, 1.0]) {
    k.part(stone, cyl(0.19, 0.22, 2.1, (x, 0.03, 0), 8));
    k.part(
      matte(0x13A3A0, c2: 0x0B6D76, glow: 0.08),
      lathe(_onion(0.27, 0.52), 14).move(x, 1.14, 0),
    );
    k.part(
      gold,
      join([
        cyl(0.26, 0.26, 0.09, (x, 1.1, 0), 8),
        ball(0.06, (x, 1.7, 0), 8, 6),
      ]),
    );
  }
  // The gold trim around the doorway.
  k.part(
    gold,
    slab([
      ..._arch(0.59, -0.14, 0.77),
      ..._arch(0.49, -0.14, 0.64).reversed,
    ], 0.44),
    bias: 0.1,
  );
  k.part(
    light(0xFF9D1F, 0xFFF0B8, glow: 1.15, flow: 2.2),
    slab(_arch(0.5, -0.14, 0.66), 0.04).move(0, 0, -0.08),
  );
  k
    ..glow((0, -0.35, 0.3), 0.85, 0xFFBF4A, 0.55)
    ..glow((0, 0, -0.6), 1.6, 0x35B8C8, 0.3)
    ..dust(14, 1.3, 0xFFE6A8);
}

/// JUZ_15: a bridge of three arches over water of light.
void bridge(TreasureModel k) {
  double deck(double x) => 0.34 - 0.2 * x * x;
  List<(double, double)> arch(double x, double r, double h) => [
    for (var i = 0; i <= 10; i++)
      (
        x + math.cos(i / 10 * math.pi) * r,
        -0.62 + math.sin(i / 10 * math.pi) * h,
      ),
  ];
  k.part(
    matte(0xE08A5A, c2: 0x9C4A3A),
    slab([
      (-1.55, -0.62),
      ...arch(-1.0, 0.3, 0.52).reversed,
      ...arch(0, 0.45, 0.82).reversed,
      ...arch(1.0, 0.3, 0.52).reversed,
      (1.55, -0.62),
      for (var i = 20; i >= 0; i--)
        (-1.55 + 3.1 * i / 20, deck(-1.55 + 3.1 * i / 20)),
    ], 0.6),
  );
  for (final z in const [0.27, -0.27]) {
    k.part(
      gold,
      join([
        tubeAlong(
          [
            for (var i = 0; i < 9; i++)
              (-1.55 + 3.1 * i / 8, deck(-1.55 + 3.1 * i / 8) + 0.28, z),
          ],
          0.055,
          seg: 24,
          side: 6,
        ),
        for (var i = 0; i <= 8; i++)
          cyl(0.04, 0.04, 0.28, (
            -1.55 + 3.1 * i / 8,
            deck(-1.55 + 3.1 * i / 8) + 0.14,
            z,
          ), 6),
      ]),
    );
  }
  final lamp = light(0xFFC23A, 0xFFF6C8, glow: 1.6);
  for (final x in const [-1.55, 0.0, 1.55]) {
    final y = deck(x) + (x == 0 ? 0.72 : 0.56);
    k.part(
      gold,
      join([
        cyl(0.03, 0.045, y - deck(x), (x, (y + deck(x)) / 2, 0.27), 7),
        cone(0.14, 0.15, 6).move(x, y + 0.21, 0.27),
      ]),
    );
    k.part(lamp, ball(0.11, (x, y + 0.07, 0.27), 10, 8));
    k.glow((x, y + 0.07, 0.4), 0.38, 0xFFC23A, 0.75);
  }
  final water = k.node(null, (0, -0.72, 0));
  k.part(
    light(0x0A7FB8, 0x8FF6FF, glow: 0.95, flow: 3),
    cyl(1, 1, 0.06, (0, 0, 0), 36).scale(1.8, 1, 0.85),
    on: water,
  );
  for (var i = 0; i < 2; i++) {
    final ripple = k.node(water, (0, 0.05, 0))
      ..animate = (n, t) {
        final s = (t * 0.35 + i / 2) % 1;
        n
          ..sx = 0.4 + s * 2.6
          ..sz = 0.4 + s * 1.4;
      };
    k.part(
      light(0xBDF8FF, 0xFFFFFF),
      ring(0.4, 0.014, (0, 0, 0), 32, 4).rx(math.pi / 2),
      on: ripple,
      bias: 0.3,
    );
  }
  k
    ..glow((0, -0.6, -0.3), 1.7, 0x24C8E8, 0.35)
    ..dust(14, 1.5, 0xCFFAFF);
}

/// JUZ_20: a great turquoise dome with golden ribs and lit windows.
void dome(TreasureModel k) {
  k.part(
    matte(0xF3E2BD, c2: 0xC99C66),
    join([
      cyl(0.9, 0.9, 0.56, (0, -0.62, 0), 16),
      cyl(1.08, 1.14, 0.16, (0, -0.98, 0), 8),
      cyl(1.24, 1.3, 0.14, (0, -1.12, 0), 8),
    ]),
  );
  k.part(
    light(0xFFA526, 0xFFF0B0, glow: 1.3, flow: 3),
    join([
      for (var i = 0; i < 16; i++)
        slab(const [
          (-0.07, -0.17),
          (0.07, -0.17),
          (0.07, 0.07),
          (0, 0.18),
          (-0.07, 0.07),
        ], 0.03).move(0, -0.62, 0.9).ry((i + 0.5) / 16 * tau),
    ]),
    bias: 0.05,
  );
  final profile = _onion(1.02, 1.62);
  k.part(metal(0x14B8B0), lathe(profile, 32).move(0, -0.3, 0));
  k.part(
    gold,
    join([
      for (var i = 0; i < 8; i++)
        tubeAlong(
          [
            for (final (r, y) in profile)
              (
                math.sin(i / 8 * tau) * (r + 0.012),
                y - 0.3,
                math.cos(i / 8 * tau) * (r + 0.012),
              ),
          ],
          0.032,
          seg: 20,
          side: 5,
        ),
      ring(0.91, 0.065, (0, 0, 0), 44, 7).rx(math.pi / 2).move(0, -0.32, 0),
      cyl(0.03, 0.05, 0.36, (0, 1.46, 0), 7),
      ball(0.12, (0, 1.4, 0), 10, 8),
      ball(0.08, (0, 1.6, 0), 8, 6),
      ball(0.045, (0, 1.73, 0), 8, 6),
    ]),
    bias: 0.05,
  );
  final halo = k.node(null, (0, -0.2, 0))..animate = (n, t) => n.ry = t * 0.5;
  k.part(
    light(0xFFD66B, 0xFFFFFF, glow: 1.6),
    join([
      for (var i = 0; i < 8; i++)
        ball(
          0.05,
          (
            math.sin(i / 8 * tau) * 1.25,
            math.sin(i * 2.4) * 0.09,
            math.cos(i / 8 * tau) * 1.25,
          ),
          7,
          5,
        ),
    ]),
    on: halo,
  );
  k
    ..glow((0, 1.6, 0.1), 0.42, 0xFFE28A, 0.85)
    ..glow((0, 0, -1), 1.7, 0x22D3C8, 0.4)
    ..dust(18, 1.45, 0xFFF0C4);
}

/// JUZ_25: a slender minaret with two balconies, its crown alight.
void minaret(TreasureModel k) {
  final tower = k.node()
    ..animate = (n, t) {
      n
        ..sx = 1.85
        ..sz = 1.85;
    };
  final stone = matte(0xF6E7C4, c2: 0xC58F5E);
  final teal = metal(0x1783C9);
  k.part(
    stone,
    join([
      cyl(0.46, 0.52, 0.34, (0, -1.72, 0), 8),
      cyl(0.25, 0.33, 1.5, (0, -0.82, 0), 12),
      cyl(0.19, 0.22, 0.86, (0, 0.46, 0), 12),
      cyl(0.13, 0.15, 0.4, (0, 1.19, 0), 10),
    ]),
    on: tower,
  );
  k.part(
    teal,
    join([
      cyl(0.3, 0.3, 0.2, (0, -1.0, 0), 12),
      cyl(0.225, 0.23, 0.2, (0, 0.5, 0), 12),
      lathe(_onion(0.29, 0.66), 18).move(0, 1.52, 0),
    ]),
    on: tower,
    bias: 0.05,
  );
  for (final (y, r) in const [(-0.04, 0.47), (0.95, 0.38)]) {
    k.part(stone, cyl(r, r * 0.55, 0.18, (0, y - 0.07, 0), 16), on: tower);
    k.part(
      gold,
      join([
        for (var i = 0; i < 10; i++)
          cyl(0.02, 0.02, 0.16, (
            math.sin(i / 10 * tau) * (r - 0.03),
            y + 0.09,
            math.cos(i / 10 * tau) * (r - 0.03),
          ), 5),
        ring(
          r - 0.03,
          0.03,
          (0, 0, 0),
          28,
          5,
        ).rx(math.pi / 2).move(0, y + 0.17, 0),
      ]),
      on: tower,
    );
  }
  k.part(
    gold,
    join([
      cyl(0.2, 0.2, 0.08, (0, 1.43, 0), 14),
      cyl(0.022, 0.032, 0.34, (0, 2.24, 0), 6),
      ball(0.08, (0, 2.2, 0), 8, 6),
      ball(0.045, (0, 2.4, 0), 8, 6),
    ]),
    on: tower,
  );
  k.part(
    light(0xFFA81F, 0xFFF3BD, glow: 1.45),
    join([
      for (final (y, r) in const [
        (-1.34, 0.32),
        (-0.5, 0.27),
        (0.24, 0.21),
        (1.18, 0.145),
      ])
        for (var i = 0; i < 4; i++)
          box(0.085, 0.22, 0.02, (0, y, r)).ry(i / 4 * tau + 0.3),
    ]),
    on: tower,
    bias: 0.08,
  );
  final lights = k.node(null, (0, 1.18, 0))..animate = (n, t) => n.ry = t * 0.9;
  k.part(
    light(0xFFF3A0, 0xFFFFFF, glow: 1.6),
    join([
      ball(0.06, (0.7, 0, 0), 7, 5),
      ball(0.06, (-0.7, 0.1, 0), 7, 5),
      ball(0.05, (0, -0.1, 0.7), 7, 5),
    ]),
    on: lights,
  );
  k
    ..glow((0, 1.25, 0.2), 0.8, 0xFFCB52, 0.75)
    ..glow((0, 2.3, 0.1), 0.36, 0xFFF0B0, 0.85)
    ..dust(16, 1.2, 0xFFF0C4);
}

/// JUZ_30: a whole city of light on a floating rock, under a ring of stars.
void glowingCity(TreasureModel k) {
  final world = k.node()
    ..animate = (n, t) {
      n
        ..y = 0.05 * math.sin(t * 0.9)
        ..ry = math.sin(t * 0.35) * 0.32;
    };
  k.part(
    matte(0x57407A, c2: 0x241A3D),
    cone(1.5, 1.15, 9).rx(math.pi).move(0, -0.92, 0),
    on: world,
  );
  k.part(matte(0x1F8A6A), cyl(1.52, 1.5, 0.1, (0, -0.32, 0), 9), on: world);
  k.part(
    gold,
    ring(1.5, 0.05, (0, 0, 0), 48, 6).rx(math.pi / 2).move(0, -0.27, 0),
    on: world,
    bias: 0.05,
  );
  final walls = <Geo>[], domes = <Geo>[], caps = <Geo>[], panes = <Geo>[];
  void house(double x, double z, double w, double h, String top) {
    walls.add(box(w, h, w, (x, -0.27 + h / 2, z)));
    if (top == 'dome') {
      domes.add(lathe(_onion(w * 0.56, w * 0.85), 12).move(x, -0.27 + h, z));
    }
    if (top == 'spire') {
      caps.add(cone(w * 0.72, w * 1.5, 8).move(x, -0.27 + h + w * 0.75, z));
    }
    if (top == 'flat') {
      caps.add(box(w * 1.16, 0.06, w * 1.16, (x, -0.27 + h + 0.03, z)));
    }
    for (var row = 0; row < math.max(1, (h / 0.24).floor()); row++) {
      for (final dx in w > 0.3 ? const [-0.22, 0.22] : const [0.0]) {
        panes.add(
          box(0.065, 0.11, 0.02, (
            x + dx * w,
            -0.13 + row * 0.23,
            z + w / 2 + 0.012,
          )),
        );
      }
    }
  }

  house(0, -0.15, 0.62, 0.86, 'flat');
  house(-0.62, 0.1, 0.34, 0.46, 'dome');
  house(0.64, 0.12, 0.36, 0.56, 'dome');
  house(-1.02, -0.1, 0.2, 1.12, 'spire');
  house(1.04, -0.12, 0.2, 1.3, 'spire');
  house(-0.44, -0.66, 0.18, 1.34, 'spire');
  house(0.5, -0.7, 0.3, 0.8, 'flat');
  house(-0.3, 0.62, 0.3, 0.26, 'flat');
  house(0.3, 0.7, 0.26, 0.34, 'dome');
  house(-0.9, 0.55, 0.22, 0.3, 'flat');
  house(0.95, 0.55, 0.22, 0.24, 'flat');
  house(0.02, 0.98, 0.2, 0.2, 'dome');
  k.part(matte(0xFFD99A, c2: 0xC9744A, glow: 0.1), join(walls), on: world);
  k.part(metal(0x17C6BD), join(domes), on: world);
  k.part(metal(0xD9516E), join(caps), on: world);
  k.part(
    light(0xFFB02E, 0xFFF6C0, glow: 1.7),
    join(panes),
    on: world,
    bias: 0.06,
  );
  k.part(
    gold,
    join([
      lathe(_onion(0.46, 0.82), 20).move(0, 0.65, -0.15),
      ball(0.09, (0, 1.52, -0.15), 8, 6),
      ball(0.05, (0, 1.68, -0.15), 8, 6),
      cyl(0.022, 0.022, 0.3, (0, 1.55, -0.15), 6),
    ]),
    on: world,
  );
  k.part(
    light(0x0A86D8, 0x9FEFFF, glow: 1, flow: 7, twoSided: true),
    sheet(
      (u, v) => (
        (v - 0.5) * 0.14 * (1 + u) + 0.62,
        -0.3 - u * u * 0.95,
        1.4 + u * 0.14,
      ),
      8,
      2,
    ),
    on: world,
    bias: 0.2,
  );
  final tilt = k.node(world, (0, 0.55, 0))..rx = 0.22;
  final crown = k.node(tilt)..animate = (n, t) => n.ry = t * 0.4;
  k.part(
    light(0xFFD66B, 0xFFFFFF, glow: 1.5),
    join([
      ring(1.72, 0.026, (0, 0, 0), 64, 4).rx(math.pi / 2),
      for (var i = 0; i < 12; i++)
        ball(
          0.09,
          (math.cos(i / 12 * tau) * 1.72, 0, math.sin(i / 12 * tau) * 1.72),
          6,
          4,
        ),
    ]),
    on: crown,
  );
  k
    ..glow((0, 0.45, -0.9), 2.1, 0x8B5CF6, 0.55)
    ..glow((0, 0.8, -1.2), 2.2, 0xFFC23A, 0.5, null, true)
    ..glow((0, 0.15, 0.9), 1.15, 0xFFB83A, 0.3)
    ..glow((0, 1.6, -0.1), 0.6, 0xFFE28A, 0.9)
    ..dust(40, 1.75, 0xFFF0C4);
}
