/// Triangle meshes for the treasures, built in code. Y is up, Z towards the
/// viewer. Every triangle keeps its own three positions and normals.
library;

import 'dart:math' as math;

const tau = math.pi * 2;

typedef P = (double, double, double);

P add(P a, P b) => (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);
P sub(P a, P b) => (a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3);
P mul(P a, double s) => (a.$1 * s, a.$2 * s, a.$3 * s);
double dot(P a, P b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;
P cross(P a, P b) => (
  a.$2 * b.$3 - a.$3 * b.$2,
  a.$3 * b.$1 - a.$1 * b.$3,
  a.$1 * b.$2 - a.$2 * b.$1,
);
P unit(P a) {
  final l = math.sqrt(dot(a, a));
  return l < 1e-9 ? (0, 1, 0) : mul(a, 1 / l);
}

/// Three positions and three normals per triangle, nine numbers each.
class Geo {
  final List<double> pos = [];
  final List<double> nrm = [];

  int get length => pos.length ~/ 9;

  void tri(P a, P b, P c, [P? na, P? nb, P? nc]) {
    final flat = na == null ? unit(cross(sub(b, a), sub(c, a))) : null;
    for (final p in [a, b, c]) {
      pos
        ..add(p.$1)
        ..add(p.$2)
        ..add(p.$3);
    }
    for (final n in [na ?? flat!, nb ?? flat!, nc ?? flat!]) {
      nrm
        ..add(n.$1)
        ..add(n.$2)
        ..add(n.$3);
    }
  }

  void quad(P a, P b, P c, P d, [P? na, P? nb, P? nc, P? nd]) {
    tri(a, b, c, na, nb, nc);
    tri(a, c, d, na, nc, nd);
  }

  void append(Geo other) {
    pos.addAll(other.pos);
    nrm.addAll(other.nrm);
  }

  void _map(P Function(P) point, P Function(P) normal) {
    for (var i = 0; i < pos.length; i += 3) {
      final p = point((pos[i], pos[i + 1], pos[i + 2]));
      final n = unit(normal((nrm[i], nrm[i + 1], nrm[i + 2])));
      pos[i] = p.$1;
      pos[i + 1] = p.$2;
      pos[i + 2] = p.$3;
      nrm[i] = n.$1;
      nrm[i + 1] = n.$2;
      nrm[i + 2] = n.$3;
    }
  }

  Geo move(double x, double y, double z) {
    _map((p) => (p.$1 + x, p.$2 + y, p.$3 + z), (n) => n);
    return this;
  }

  Geo scale(double x, double y, double z) {
    _map(
      (p) => (p.$1 * x, p.$2 * y, p.$3 * z),
      (n) => (n.$1 / x, n.$2 / y, n.$3 / z),
    );
    return this;
  }

  Geo rx(double a) {
    final c = math.cos(a), s = math.sin(a);
    P f(P p) => (p.$1, p.$2 * c - p.$3 * s, p.$2 * s + p.$3 * c);
    _map(f, f);
    return this;
  }

  Geo ry(double a) {
    final c = math.cos(a), s = math.sin(a);
    P f(P p) => (p.$1 * c + p.$3 * s, p.$2, p.$3 * c - p.$1 * s);
    _map(f, f);
    return this;
  }

  Geo rz(double a) {
    final c = math.cos(a), s = math.sin(a);
    P f(P p) => (p.$1 * c - p.$2 * s, p.$1 * s + p.$2 * c, p.$3);
    _map(f, f);
    return this;
  }
}

Geo join(Iterable<Geo> pieces) {
  final out = Geo();
  for (final piece in pieces) {
    out.append(piece);
  }
  return out;
}

/// A profile of (radius, height) points turned around the Y axis. Edges that
/// bend sharply stay crisp; [seg] of 12 or fewer gives flat sides.
Geo lathe(List<(double, double)> profile, [int seg = 28]) {
  final geo = Geo();
  // Outward normal of each profile segment in (radius, height).
  final normals = <(double, double)>[];
  for (var i = 0; i < profile.length - 1; i++) {
    final dr = profile[i + 1].$1 - profile[i].$1;
    final dy = profile[i + 1].$2 - profile[i].$2;
    final l = math.sqrt(dr * dr + dy * dy);
    normals.add(l < 1e-9 ? (1, 0) : (dy / l, -dr / l));
  }
  (double, double) at(int segment, int vertex) {
    final own = normals[segment];
    final other = vertex == segment ? segment - 1 : segment + 1;
    if (other < 0 || other >= normals.length) return own;
    final n = normals[other];
    if (own.$1 * n.$1 + own.$2 * n.$2 < 0.6) return own;
    final x = own.$1 + n.$1, y = own.$2 + n.$2;
    final l = math.sqrt(x * x + y * y);
    return (x / l, y / l);
  }

  final flat = seg <= 12;
  for (var i = 0; i < profile.length - 1; i++) {
    final (r0, y0) = profile[i];
    final (r1, y1) = profile[i + 1];
    final n0 = at(i, i), n1 = at(i, i + 1);
    for (var j = 0; j < seg; j++) {
      final a = j / seg * tau, b = (j + 1) / seg * tau, m = (a + b) / 2;
      P p(double r, double y, double t) =>
          (r * math.sin(t), y, r * math.cos(t));
      P n((double, double) v, double t) =>
          (v.$1 * math.sin(t), v.$2, v.$1 * math.cos(t));
      final na = flat ? m : a, nb = flat ? m : b;
      if (r0 > 1e-6) {
        geo.tri(
          p(r0, y0, a),
          p(r0, y0, b),
          p(r1, y1, b),
          n(n0, na),
          n(n0, nb),
          n(n1, nb),
        );
      }
      if (r1 > 1e-6) {
        geo.tri(
          p(r0, y0, a),
          p(r1, y1, b),
          p(r1, y1, a),
          n(n0, na),
          n(n1, nb),
          n(n1, na),
        );
      }
    }
  }
  return geo;
}

Geo ball(double r, [P at = (0, 0, 0), int seg = 20, int rings = 14]) {
  final geo = Geo();
  P dir(int i, int j) {
    final v = i / rings * math.pi - math.pi / 2;
    final u = j / seg * tau;
    return (math.cos(v) * math.sin(u), math.sin(v), math.cos(v) * math.cos(u));
  }

  final flat = seg <= 10;
  for (var i = 0; i < rings; i++) {
    for (var j = 0; j < seg; j++) {
      final d = [dir(i, j), dir(i, j + 1), dir(i + 1, j + 1), dir(i + 1, j)];
      final p = [for (final v in d) add(mul(v, r), at)];
      if (i > 0) {
        flat
            ? geo.tri(p[0], p[1], p[2])
            : geo.tri(p[0], p[1], p[2], d[0], d[1], d[2]);
      }
      if (i < rings - 1) {
        flat
            ? geo.tri(p[0], p[2], p[3])
            : geo.tri(p[0], p[2], p[3], d[0], d[2], d[3]);
      }
    }
  }
  return geo;
}

/// An upright cylinder, [top] and [bottom] radius.
Geo cyl(
  double top,
  double bottom,
  double h, [
  P at = (0, 0, 0),
  int seg = 24,
]) => lathe([
  (0, -h / 2),
  (bottom, -h / 2),
  (top, h / 2),
  (0, h / 2),
], seg).move(at.$1, at.$2, at.$3);

Geo cone(double r, double h, int seg) =>
    lathe([(0, -h / 2), (r, -h / 2), (0, h / 2)], seg);

Geo box(double w, double h, double d, [P at = (0, 0, 0)]) {
  final geo = Geo();
  final x = w / 2, y = h / 2, z = d / 2;
  geo
    ..quad((-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z))
    ..quad((x, -y, -z), (-x, -y, -z), (-x, y, -z), (x, y, -z))
    ..quad((x, -y, z), (x, -y, -z), (x, y, -z), (x, y, z))
    ..quad((-x, -y, -z), (-x, -y, z), (-x, y, z), (-x, y, -z))
    ..quad((-x, y, z), (x, y, z), (x, y, -z), (-x, y, -z))
    ..quad((-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z));
  return geo.move(at.$1, at.$2, at.$3);
}

/// A torus in the XY plane.
Geo ring(
  double r,
  double thick, [
  P at = (0, 0, 0),
  int seg = 40,
  int side = 8,
  double arc = tau,
]) {
  final geo = Geo();
  (P, P) point(int i, int j) {
    final u = i / seg * arc, v = j / side * tau;
    final n = (
      math.cos(v) * math.cos(u),
      math.cos(v) * math.sin(u),
      math.sin(v),
    );
    final c = (r * math.cos(u), r * math.sin(u), 0.0);
    return (add(add(c, mul(n, thick)), at), n);
  }

  for (var i = 0; i < seg; i++) {
    for (var j = 0; j < side; j++) {
      final a = point(i, j), b = point(i + 1, j);
      final c = point(i + 1, j + 1), d = point(i, j + 1);
      geo.quad(a.$1, b.$1, c.$1, d.$1, a.$2, b.$2, c.$2, d.$2);
    }
  }
  return geo;
}

/// A round tube through [points], its radius scaled by [taper] along the way.
Geo tubeAlong(
  List<P> points,
  double r, {
  int seg = 32,
  int side = 7,
  double Function(double u)? taper,
}) {
  P at(double u) {
    final n = points.length - 1;
    final s = (u * n).clamp(0.0, n.toDouble());
    final i = math.min(s.floor(), n - 1);
    final t = s - i;
    P get(int k) => points[k.clamp(0, n)];
    final p0 = get(i - 1), p1 = get(i), p2 = get(i + 1), p3 = get(i + 2);
    double c(double a, double b, double d, double e) =>
        0.5 *
        (2 * b +
            (d - a) * t +
            (2 * a - 5 * b + 4 * d - e) * t * t +
            (3 * b - a - 3 * d + e) * t * t * t);
    return (
      c(p0.$1, p1.$1, p2.$1, p3.$1),
      c(p0.$2, p1.$2, p2.$2, p3.$2),
      c(p0.$3, p1.$3, p2.$3, p3.$3),
    );
  }

  final rings = <List<(P, P)>>[];
  P? previous;
  for (var i = 0; i <= seg; i++) {
    final u = i / seg;
    final c = at(u);
    final tangent = unit(
      sub(at(math.min(1, u + 0.01)), at(math.max(0, u - 0.01))),
    );
    // Carry the frame along so the tube does not twist.
    var normal = previous == null
        ? unit(cross(tangent, tangent.$3.abs() < 0.9 ? (0, 0, 1) : (1, 0, 0)))
        : unit(sub(previous, mul(tangent, dot(previous, tangent))));
    previous = normal;
    final binormal = cross(tangent, normal);
    final radius = r * (taper?.call(u) ?? 1);
    rings.add([
      for (var j = 0; j <= side; j++)
        () {
          final v = j / side * tau;
          final n = add(mul(normal, math.cos(v)), mul(binormal, math.sin(v)));
          return (add(c, mul(n, radius)), n);
        }(),
    ]);
  }
  final geo = Geo();
  for (var i = 0; i < seg; i++) {
    for (var j = 0; j < side; j++) {
      final a = rings[i][j], b = rings[i + 1][j];
      final c = rings[i + 1][j + 1], d = rings[i][j + 1];
      geo.quad(a.$1, b.$1, c.$1, d.$1, a.$2, b.$2, c.$2, d.$2);
    }
  }
  return geo;
}

/// A surface from a function of (u, v), both 0 to 1.
Geo sheet(P Function(double u, double v) f, int nu, int nv) {
  final geo = Geo();
  (P, P) point(int i, int j) {
    final u = i / nu, v = j / nv;
    const e = 0.004;
    final du = sub(f(math.min(1, u + e), v), f(math.max(0, u - e), v));
    final dv = sub(f(u, math.min(1, v + e)), f(u, math.max(0, v - e)));
    return (f(u, v), unit(cross(du, dv)));
  }

  for (var i = 0; i < nu; i++) {
    for (var j = 0; j < nv; j++) {
      final a = point(i, j), b = point(i + 1, j);
      final c = point(i + 1, j + 1), d = point(i, j + 1);
      geo.quad(a.$1, b.$1, c.$1, d.$1, a.$2, b.$2, c.$2, d.$2);
    }
  }
  return geo;
}

/// A flat outline given depth, centred on z. The faces are gently domed in
/// shading so that light slides across them.
Geo slab(List<(double, double)> outline, double depth) {
  final points = [...outline];
  var area = 0.0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i], b = points[(i + 1) % points.length];
    area += a.$1 * b.$2 - b.$1 * a.$2;
  }
  if (area < 0) points.setAll(0, points.reversed.toList());
  var cx = 0.0, cy = 0.0, reach = 0.0;
  for (final p in points) {
    cx += p.$1 / points.length;
    cy += p.$2 / points.length;
  }
  for (final p in points) {
    reach = math.max(reach, math.max((p.$1 - cx).abs(), (p.$2 - cy).abs()));
  }
  P dome((double, double) p, double sign) =>
      unit(((p.$1 - cx) / reach * 0.45, (p.$2 - cy) / reach * 0.45, sign));

  final geo = Geo();
  final z = depth / 2;
  for (final (a, b, c) in _earClip(points)) {
    geo
      ..tri(
        (a.$1, a.$2, z),
        (b.$1, b.$2, z),
        (c.$1, c.$2, z),
        dome(a, 1),
        dome(b, 1),
        dome(c, 1),
      )
      ..tri(
        (a.$1, a.$2, -z),
        (c.$1, c.$2, -z),
        (b.$1, b.$2, -z),
        dome(a, -1),
        dome(c, -1),
        dome(b, -1),
      );
  }
  for (var i = 0; i < points.length; i++) {
    final a = points[i], b = points[(i + 1) % points.length];
    final n = unit((b.$2 - a.$2, a.$1 - b.$1, 0));
    geo.quad(
      (a.$1, a.$2, z),
      (a.$1, a.$2, -z),
      (b.$1, b.$2, -z),
      (b.$1, b.$2, z),
      n,
      n,
      n,
      n,
    );
  }
  return geo;
}

/// The band between two outlines with the same number of points.
Geo frame(
  List<(double, double)> outer,
  List<(double, double)> inner,
  double depth,
) {
  assert(outer.length == inner.length);
  final geo = Geo();
  final z = depth / 2;
  for (var i = 0; i < outer.length; i++) {
    final j = (i + 1) % outer.length;
    final a = outer[i], b = outer[j], c = inner[j], d = inner[i];
    for (final s in const [1.0, -1.0]) {
      final na = unit((a.$1 * 0.3, a.$2 * 0.3, s));
      final nb = unit((b.$1 * 0.3, b.$2 * 0.3, s));
      final nc = unit((-c.$1 * 0.3, -c.$2 * 0.3, s));
      final nd = unit((-d.$1 * 0.3, -d.$2 * 0.3, s));
      geo.quad(
        (a.$1, a.$2, z * s),
        (b.$1, b.$2, z * s),
        (c.$1, c.$2, z * s),
        (d.$1, d.$2, z * s),
        na,
        nb,
        nc,
        nd,
      );
    }
    for (final (p, q, s) in [(a, b, 1.0), (d, c, -1.0)]) {
      final n = unit(((q.$2 - p.$2) * s, (p.$1 - q.$1) * s, 0));
      geo.quad(
        (p.$1, p.$2, z),
        (p.$1, p.$2, -z),
        (q.$1, q.$2, -z),
        (q.$1, q.$2, z),
        n,
        n,
        n,
        n,
      );
    }
  }
  return geo;
}

/// Triangles of a counter-clockwise polygon without holes.
List<((double, double), (double, double), (double, double))> _earClip(
  List<(double, double)> polygon,
) {
  final left = [...polygon];
  final out = <((double, double), (double, double), (double, double))>[];
  double turn((double, double) a, (double, double) b, (double, double) c) =>
      (b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1);
  var guard = 0;
  while (left.length > 3 && guard++ < 2000) {
    var clipped = false;
    for (var i = 0; i < left.length; i++) {
      final a = left[(i - 1 + left.length) % left.length];
      final b = left[i];
      final c = left[(i + 1) % left.length];
      if (turn(a, b, c) <= 1e-9) continue;
      final blocked = left.any(
        (p) =>
            p != a &&
            p != b &&
            p != c &&
            turn(a, b, p) >= 0 &&
            turn(b, c, p) >= 0 &&
            turn(c, a, p) >= 0,
      );
      if (blocked) continue;
      out.add((a, b, c));
      left.removeAt(i);
      clipped = true;
      break;
    }
    if (!clipped) left.removeAt(0);
  }
  if (left.length == 3) out.add((left[0], left[1], left[2]));
  return out;
}

/// Points alternating between [outer] and [inner] radius, first one up.
List<(double, double)> starOutline(int points, double outer, double inner) => [
  for (var i = 0; i < points * 2; i++)
    (
      math.sin(i / (points * 2) * tau) * (i.isOdd ? inner : outer),
      math.cos(i / (points * 2) * tau) * (i.isOdd ? inner : outer),
    ),
];

Geo torusKnot(double radius, double thick, int seg, int side, int p, int q) {
  P at(double u) {
    final a = u * p * tau;
    final qp = q / p * a;
    return (
      radius * (2 + math.cos(qp)) * 0.5 * math.cos(a),
      radius * (2 + math.cos(qp)) * 0.5 * math.sin(a),
      radius * math.sin(qp) * 0.5,
    );
  }

  return tubeAlong(
    [for (var i = 0; i <= 100; i++) at(i / 100)],
    thick,
    seg: seg,
    side: side,
  );
}
