import 'dart:math' as math;

import '../geometry.dart';
import '../model.dart';

/// EXCELLENT_10: a brilliant-cut rose gem.
void cutGem(TreasureModel k) {
  final g = k.node()
    ..animate = (n, t) {
      n
        ..ry = t * 0.5
        ..y = 0.05 * math.sin(t * 1.4);
    };
  k.part(
    gem(0xE60F62, 0xFF5C9D),
    lathe(const [
      (0, -1.0),
      (1.08, 0.16),
      (1.08, 0.24),
      (0.82, 0.55),
      (0.56, 0.7),
      (0, 0.7),
    ], 10),
    on: g,
  );
  k
    ..glow((0, 0, -0.8), 1.4, 0xFF3D86, 0.5)
    ..glow((-0.62, 0.52, 0.85), 0.3, 0xFFFFFF, 0.8)
    ..glow((0.7, 0.2, 0.9), 0.24, 0xFFFFFF, 0.7)
    ..dust(16, 1.3, 0xFFC2DA);
}

/// EXCELLENT_50: a sapphire held inside a turning eight-point star.
void starGem(TreasureModel k) {
  final front = k.node(null, (0, 0, 0.04))..animate = (n, t) => n.rz = t * 0.2;
  k.part(
    gold,
    frame(starOutline(8, 1.22, 0.88), starOutline(8, 0.74, 0.66), 0.14),
    on: front,
  );
  k.part(
    light(0x8FD8FF, 0xFFFFFF, glow: 1.4),
    join([
      for (var i = 0; i < 8; i++)
        ball(
          0.08,
          (math.sin(i / 8 * tau) * 1.02, math.cos(i / 8 * tau) * 1.02, 0.12),
          8,
          6,
        ),
    ]),
    on: front,
  );
  final back = k.node(null, (0, 0, -0.2))
    ..animate = (n, t) => n.rz = math.pi / 8 - t * 0.2;
  k.part(
    metal(0x4F74FF),
    frame(starOutline(8, 1.16, 0.8), starOutline(8, 0.66, 0.6), 0.08),
    on: back,
  );
  final core = k.node()
    ..animate = (n, t) {
      n
        ..ry = math.sin(t * 0.9) * 0.5
        ..rz = math.pi / 8;
    };
  k.part(
    gem(0x2456FF, 0x6FD8FF),
    lathe(const [
      (0, -0.34),
      (0.62, -0.04),
      (0.62, 0.04),
      (0.38, 0.3),
      (0, 0.3),
    ], 8).rx(math.pi / 2),
    on: core,
  );
  k.part(silver, ring(0.64, 0.05, (0, 0, 0), 8, 6), on: core);
  k
    ..glow((0, 0, -0.5), 1.6, 0x3B6CFF, 0.6)
    ..dust(18, 1.45, 0xBFE4FF);
}
