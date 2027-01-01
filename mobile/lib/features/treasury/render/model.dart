/// What a treasure is made of: parts hanging from nodes, lights and sparks.
library;

import 'dart:ui' show Color;

import 'geometry.dart';

enum Surface { metal, glass, gem, light, pearl, matte }

class Look {
  const Look(
    this.surface,
    this.color, {
    Color? color2,
    this.alpha = 1,
    this.glow = 0,
    this.flow = 4,
    this.twoSided = false,
  }) : color2 = color2 ?? color;

  final Surface surface;
  final Color color;
  final Color color2;
  final double alpha;
  final double glow;

  /// Size of the moving pattern inside a light.
  final double flow;

  /// Seen from both sides: ribbons, leaves, flags.
  final bool twoSided;
}

Look metal(int c, {bool twoSided = false}) =>
    Look(Surface.metal, Color(0xFF000000 | c), twoSided: twoSided);
const gold = Look(Surface.metal, Color(0xFFF2BD4C));
const brass = Look(Surface.metal, Color(0xFFC08A3E));
const silver = Look(Surface.metal, Color(0xFFC9D6DE));
Look glass(int c, int c2, double alpha) => Look(
  Surface.glass,
  Color(0xFF000000 | c),
  color2: Color(0xFF000000 | c2),
  alpha: alpha,
);
Look gem(int c, int c2) =>
    Look(Surface.gem, Color(0xFF000000 | c), color2: Color(0xFF000000 | c2));
Look light(
  int c,
  int c2, {
  double glow = 1.2,
  double flow = 4,
  bool twoSided = false,
}) => Look(
  Surface.light,
  Color(0xFF000000 | c),
  color2: Color(0xFF000000 | c2),
  glow: glow,
  flow: flow,
  twoSided: twoSided,
);
Look pearl(int c) => Look(Surface.pearl, Color(0xFF000000 | c));
Look matte(int c, {int? c2, double glow = 0}) => Look(
  Surface.matte,
  Color(0xFF000000 | c),
  color2: Color(0xFF000000 | (c2 ?? c)),
  glow: glow,
);

/// A moving joint. [animate] runs before every drawn frame and must set what
/// it changes from the time alone.
class Node {
  Node([this.parent, P at = (0, 0, 0)]) : x = at.$1, y = at.$2, z = at.$3;

  final Node? parent;
  double x, y, z;
  double rx = 0, ry = 0, rz = 0;
  double sx = 1, sy = 1, sz = 1;
  void Function(Node node, double t)? animate;
}

class Part {
  Part(this.node, this.look, this.geo, this.bias);

  final Node node;
  final Look look;
  final Geo geo;

  /// Draws this part as if it were this much closer, for thin inlays.
  final double bias;
}

/// A halo of light, or turning rays.
class Glow {
  Glow(this.node, this.at, this.size, this.color, this.strength, this.rays);

  final Node node;
  final P at;
  final double size;
  final Color color;
  final double strength;
  final bool rays;
}

class TreasureModel {
  final Node root = Node();
  final List<Node> nodes = [];
  final List<Part> parts = [];
  final List<Glow> glows = [];
  int sparks = 14;
  double sparkRadius = 1.3;
  Color sparkColor = const Color(0xFFFFF0C4);

  Node node([Node? parent, P at = (0, 0, 0)]) {
    final n = Node(parent ?? root, at);
    nodes.add(n);
    return n;
  }

  void part(Look look, Geo geo, {Node? on, double bias = 0}) =>
      parts.add(Part(on ?? root, look, geo, bias));

  void glow(
    P at,
    double size,
    int color, [
    double strength = 0.6,
    Node? on,
    bool rays = false,
  ]) => glows.add(
    Glow(on ?? root, at, size, Color(0xFF000000 | color), strength, rays),
  );

  void dust(int count, double radius, int color) {
    sparks = count;
    sparkRadius = radius;
    sparkColor = Color(0xFF000000 | color);
  }
}
