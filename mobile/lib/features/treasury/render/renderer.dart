/// Draws a treasure onto a canvas: projection, light, depth order. No packages
/// and no platform 3D; triangles go to [Canvas.drawVertices].
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../domain/treasure.dart';
import 'geometry.dart';
import 'model.dart';
import 'models/models.dart';

/// The pose of a still picture.
const kStillTime = 0.8;
const kStillYaw = -0.2;
const kPitch = 0.22;

const _camera = 11.0;
final _key = unit((-0.5, 0.68, 0.54));
final _side = unit((0.75, 0.1, 0.65));

/// Where the model sits, so every treasure fills its tile alike.
class _Fit {
  _Fit(this.centre, this.span, this.floor, this.halfWidth, this.low, this.high);

  final P centre;
  final double span;

  /// Lowest point, relative to [centre].
  final double floor;
  final double halfWidth;
  final double low;
  final double high;
}

final _fits = Expando<_Fit>();

class _Matrix {
  _Matrix(this.m, this.t);

  static _Matrix identity() => _Matrix([1, 0, 0, 0, 1, 0, 0, 0, 1], (0, 0, 0));

  /// Row-major 3x3.
  final List<double> m;
  final P t;

  P apply(P p) => add(turn(p), t);

  P turn(P p) => (
    m[0] * p.$1 + m[1] * p.$2 + m[2] * p.$3,
    m[3] * p.$1 + m[4] * p.$2 + m[5] * p.$3,
    m[6] * p.$1 + m[7] * p.$2 + m[8] * p.$3,
  );

  _Matrix then(_Matrix child) {
    final a = m, b = child.m;
    return _Matrix([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c],
    ], apply(child.t));
  }

  static _Matrix of(Node n) {
    final a = math.cos(n.rx), b = math.sin(n.rx);
    final c = math.cos(n.ry), d = math.sin(n.ry);
    final e = math.cos(n.rz), f = math.sin(n.rz);
    // Rx * Ry * Rz, then scale.
    return _Matrix(
      [
        c * e * n.sx,
        -c * f * n.sy,
        d * n.sz,
        (a * f + b * d * e) * n.sx,
        (a * e - b * d * f) * n.sy,
        -b * c * n.sz,
        (b * f - a * d * e) * n.sx,
        (b * e + a * d * f) * n.sy,
        a * c * n.sz,
      ],
      (n.x, n.y, n.z),
    );
  }
}

/// World matrix of every node at time [t].
Map<Node, _Matrix> _pose(TreasureModel model, double t) {
  final out = <Node, _Matrix>{model.root: _Matrix.identity()};
  for (final node in model.nodes) {
    node.animate?.call(node, t);
    // Nodes are listed parents first.
    out[node] = out[node.parent]!.then(_Matrix.of(node));
  }
  return out;
}

_Fit _fitOf(TreasureModel model) => _fits[model] ??= () {
  final pose = _pose(model, kStillTime);
  var lo = (1e9, 1e9, 1e9), hi = (-1e9, -1e9, -1e9);
  for (final part in model.parts) {
    final m = pose[part.node]!;
    final pos = part.geo.pos;
    for (var i = 0; i < pos.length; i += 3) {
      final p = m.apply((pos[i], pos[i + 1], pos[i + 2]));
      lo = (
        math.min(lo.$1, p.$1),
        math.min(lo.$2, p.$2),
        math.min(lo.$3, p.$3),
      );
      hi = (
        math.max(hi.$1, p.$1),
        math.max(hi.$2, p.$2),
        math.max(hi.$3, p.$3),
      );
    }
  }
  final centre = mul(add(lo, hi), 0.5);
  final size = sub(hi, lo);
  // Depth shows a little in height because the eye looks down.
  final span = math.max(size.$1, size.$2 + size.$3 * math.sin(kPitch) * 0.7);
  return _Fit(centre, span, lo.$2 - centre.$2, size.$1 / 2, lo.$2, hi.$2);
}();

double _hash(int a, [int b = 0, int c = 0]) {
  final v = math.sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453;
  return v - v.floorToDouble();
}

double _smooth(double a, double b, double x) {
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Brightness of the room around the treasure in direction [r].
double _env(P r) {
  final sky = 0.16 + 0.7 * _smooth(-0.6, 0.9, r.$2);
  final horizon = 0.3 * math.exp(-math.pow((r.$2 + 0.08) * 5, 2).toDouble());
  final key = math.max(0.0, dot(r, _key));
  final side = math.max(0.0, dot(r, _side));
  return sky + horizon + 1.3 * math.pow(key, 14) + 0.45 * math.pow(side, 8);
}

int _argb(double a, double r, double g, double b) {
  int c(double v) => v <= 0 ? 0 : (v >= 1 ? 255 : (v * 255).round());
  return c(a) << 24 | c(r) << 16 | c(g) << 8 | c(b);
}

/// Colour of one corner, [n] and [local] in view and model space.
int _shade(
  Look look,
  P n,
  P local,
  double height,
  double t,
  int tri,
  double shard,
) {
  final ndv = n.$3.clamp(0.0, 1.0);
  final fres = math.pow(1 - ndv, 3).toDouble();
  final reflected = (2 * n.$3 * n.$1, 2 * n.$3 * n.$2, 2 * n.$3 * n.$3 - 1);
  final key = math.max(0.0, dot(n, _key));
  final c = look.color, d = look.color2;
  var a = 1.0, r = 0.0, g = 0.0, b = 0.0;
  switch (look.surface) {
    case Surface.metal:
      final e = _env(reflected);
      final lit = e * 0.78 + 0.14 + 0.34 * key;
      final shine = math.max(0.0, e - 0.95) * 0.75 + fres * e * 0.3;
      r = c.r * lit + (c.r * 0.4 + 0.6) * shine;
      g = c.g * lit + (c.g * 0.4 + 0.6) * shine;
      b = c.b * lit + (c.b * 0.4 + 0.6) * shine;
    case Surface.glass:
      final spec = math.pow(math.max(0.0, dot(reflected, _key)), 24).toDouble();
      final body = 0.55 + 0.6 * math.pow(1 - ndv, 1.5);
      r = c.r * body + d.r * fres * 0.8 + spec;
      g = c.g * body + d.g * fres * 0.8 + spec;
      b = c.b * body + d.b * fres * 0.8 + spec;
      a = (look.alpha + fres * 0.55 + spec).clamp(0.0, 1.0);
    case Surface.gem:
      final h = _hash(tri);
      final e = _env(reflected);
      final flash =
          math.pow(math.max(0.0, math.sin(h * 20 + t * 1.7 + n.$1 * 7)), 24) *
          0.8;
      final body = 0.3 + h * h * 0.95 + 0.42 * key;
      final white = flash + math.max(0.0, e - 1.0) * 0.5 + fres * 0.25;
      r = c.r * body + d.r * (0.22 * key + h * 0.2) + white;
      g = c.g * body + d.g * (0.22 * key + h * 0.2) + white;
      b = c.b * body + d.b * (0.22 * key + h * 0.2) + white;
    case Surface.light:
      final f = look.flow;
      final flow =
          0.5 +
          0.5 *
              math.sin(local.$1 * f * 1.7 + t * 0.9) *
              math.sin(local.$2 * f * 1.3 - t * 1.4 + 1) *
              math.cos(local.$3 * f + t * 0.3);
      final m = _smooth(0.25, 0.8, flow);
      final gain = look.glow * (0.72 + 0.3 * flow);
      r = (c.r + (d.r - c.r) * m) * gain + d.r * fres * 0.6;
      g = (c.g + (d.g - c.g) * m) * gain + d.g * fres * 0.6;
      b = (c.b + (d.b - c.b) * m) * gain + d.b * fres * 0.6;
    case Surface.pearl:
      final phase = (ndv * 1.3 + local.$2 * 0.5 + t * 0.1) * tau;
      final sheen = 0.1 + 0.22 * (1 - ndv);
      final spec = math.pow(math.max(0.0, dot(reflected, _key)), 14) * 0.8;
      final body = 0.45 + 0.42 * key + 0.1 * _env(reflected);
      r = c.r * body + (0.5 + 0.5 * math.cos(phase)) * sheen + spec;
      g = c.g * body + (0.5 + 0.5 * math.cos(phase + tau / 3)) * sheen + spec;
      b =
          c.b * body +
          (0.5 + 0.5 * math.cos(phase + tau * 2 / 3)) * sheen +
          spec;
    case Surface.matte:
      final m = (height * 1.2).clamp(0.0, 1.0);
      final lit =
          0.4 + 0.68 * key + 0.16 * math.max(0.0, dot(n, _side)) + look.glow;
      final rim = fres * 0.2;
      r = (d.r + (c.r - d.r) * m) * lit + rim;
      g = (d.g + (c.g - d.g) * m) * lit + rim;
      b = (d.b + (c.b - d.b) * m) * lit + rim;
  }
  if (shard > 0) {
    final warm = shard * shard * 0.45;
    r += warm * 1.6;
    g += warm;
    b += warm * 0.35;
  }
  return _argb(a, r, g, b);
}

/// The dark see-through form of a treasure that is not earned yet.
int _ghost(P n) {
  final rim = math.pow(1 - n.$3.clamp(0.0, 1.0), 1.8).toDouble();
  final key = math.max(0.0, dot(n, _key));
  return _argb(
    1,
    0.06 + 0.07 * key + 0.24 * rim,
    0.14 + 0.19 * key + 0.55 * rim,
    0.17 + 0.22 * key + 0.58 * rim,
  );
}

/// The same form where light has filled it.
int _filled(P n) {
  final rim = math.pow(1 - n.$3.clamp(0.0, 1.0), 1.8).toDouble();
  final key = math.max(0.0, dot(n, _key));
  final lit = 0.55 + 0.5 * key;
  return _argb(
    1,
    0.93 * lit + 0.6 * rim,
    0.58 * lit + 0.45 * rim,
    0.09 * lit + 0.2 * rim,
  );
}

/// Background colours of a treasure's tile, centre then edge.
(Color, Color) tileColors(String code) => switch (familyOf(code)) {
  TreasureFamily.voice => (const Color(0xFF12486A), const Color(0xFF071726)),
  TreasureFamily.flame => (const Color(0xFF5C2C1B), const Color(0xFF1C0B0C)),
  TreasureFamily.craft => (const Color(0xFF42215F), const Color(0xFF130A22)),
  TreasureFamily.aim => (const Color(0xFF14605A), const Color(0xFF061C1C)),
  TreasureFamily.path => (const Color(0xFF23476C), const Color(0xFF0A1429)),
  TreasureFamily.heart => (const Color(0xFF4F2357), const Color(0xFF180A21)),
  TreasureFamily.award => (const Color(0xFF5E4815), const Color(0xFF1B1307)),
  TreasureFamily.other => (const Color(0xFF344654), const Color(0xFF101820)),
};

void paintTile(Canvas canvas, Rect rect, String code, {bool locked = false}) {
  var (centre, edge) = tileColors(code);
  if (locked) {
    centre = Color.lerp(centre, const Color(0xFF0C1A1E), 0.6)!;
    edge = Color.lerp(edge, const Color(0xFF081215), 0.5)!;
  }
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(rect.center.dx, rect.top + rect.height * 0.42),
        rect.longestSide * 0.66,
        [centre, edge],
      ),
  );
}

/// Draws treasure [code] into [size].
///
/// [fill] null means earned; otherwise the share of the way there, 0 to 1.
/// [assemble] below 1 shows the treasure still coming together. [time] drives
/// its own motion, [yaw] and [pitch] turn it. [burst] is the seconds since the
/// sparks were thrown out, or negative. [fit] is the share of [size] filled.
void paintTreasure(
  Canvas canvas,
  Size size, {
  required String code,
  double? fill,
  double assemble = 1,
  double time = kStillTime,
  double yaw = kStillYaw,
  double pitch = kPitch,
  double burst = -1,
  double fit = 0.8,
}) {
  final model = modelFor(code);
  final box = _fitOf(model);
  final pose = _pose(model, time);
  final locked = fill != null;
  final mid = size.center(Offset.zero);
  final scale = size.shortestSide * fit / box.span;
  final cy = math.cos(yaw), sy = math.sin(yaw);
  final cp = math.cos(pitch), sp = math.sin(pitch);
  P view(P p) {
    final x = p.$1 * cy + p.$3 * sy, z = p.$3 * cy - p.$1 * sy;
    return (x, p.$2 * cp - z * sp, p.$2 * sp + z * cp);
  }

  Offset project(P v) {
    final k = _camera / (_camera - v.$3) * scale;
    return Offset(mid.dx + v.$1 * k, mid.dy - v.$2 * k);
  }

  // Everything that gives light, behind the treasure first.
  void lights({required bool front}) {
    for (final glow in model.glows) {
      final at = view(sub(pose[glow.node]!.apply(glow.at), box.centre));
      if ((at.$3 > 0.05) != front) continue;
      final centre = project(at);
      final radius = glow.size * scale;
      final paint = Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          centre,
          radius,
          [
            glow.color.withValues(alpha: glow.strength * 0.55),
            glow.color.withValues(alpha: glow.strength * 0.16),
            glow.color.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        );
      if (!glow.rays) {
        canvas.drawCircle(centre, radius, paint);
        continue;
      }
      for (var i = 0; i < 12; i++) {
        final a = i / 12 * tau + time * 0.14;
        canvas.drawPath(
          Path()
            ..moveTo(centre.dx, centre.dy)
            ..lineTo(
              centre.dx + math.cos(a) * radius,
              centre.dy + math.sin(a) * radius,
            )
            ..lineTo(
              centre.dx + math.cos(a + 0.2) * radius,
              centre.dy + math.sin(a + 0.2) * radius,
            )
            ..close(),
          paint,
        );
      }
    }
  }

  // A soft shadow where it would stand.
  final foot = project(view((0, box.floor, 0)));
  final shadow = Rect.fromCenter(
    center: foot.translate(0, scale * 0.06),
    width: box.halfWidth * scale * 2.1,
    height: box.halfWidth * scale * 0.42,
  );
  canvas
    ..save()
    ..translate(shadow.center.dx, shadow.center.dy)
    ..scale(1, shadow.height / math.max(shadow.width, 1))
    ..drawCircle(
      Offset.zero,
      shadow.width / 2,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          math.max(shadow.width / 2, 1),
          [const Color(0x80000000), const Color(0x00000000)],
        ),
    )
    ..restore();

  if (!locked) lights(front: false);

  var count = 0;
  for (final part in model.parts) {
    count += part.geo.length;
  }
  final xy = Float32List(count * 6);
  final colors = Int32List(count * 3);
  final filled = locked ? Int32List(count * 3) : null;
  final depth = Float64List(count);
  var used = 0;
  var triangle = 0;
  var top = double.infinity, bottom = double.negativeInfinity;
  final height = math.max(box.high - box.low, 1e-3);
  final world = List<P>.filled(3, (0, 0, 0));
  final normal = List<P>.filled(3, (0, 0, 0));

  for (final part in model.parts) {
    final matrix = pose[part.node]!;
    final node = part.node;
    final scaled = node.sx != 1 || node.sy != 1 || node.sz != 1;
    final pos = part.geo.pos, nrm = part.geo.nrm;
    final look = part.look;
    final both = look.twoSided || look.surface == Surface.glass;
    for (var i = 0; i < pos.length; i += 9, triangle++) {
      for (var v = 0; v < 3; v++) {
        final o = i + v * 3;
        world[v] = matrix.apply((pos[o], pos[o + 1], pos[o + 2]));
        var n = matrix.turn((nrm[o], nrm[o + 1], nrm[o + 2]));
        if (scaled) n = unit(n);
        normal[v] = n;
      }
      var shard = 0.0;
      if (assemble < 1) {
        // The pieces fly in, cluster by cluster, turning as they come.
        final c = mul(add(add(world[0], world[1]), world[2]), 1 / 3);
        const cell = 0.34;
        final kx = (c.$1 / cell).floor(),
            ky = (c.$2 / cell).floor(),
            kz = (c.$3 / cell).floor();
        final seed = _hash(kx, ky, kz);
        final k = math
            .pow(1 - ((assemble - seed * 0.4) / 0.6).clamp(0.0, 1.0), 3)
            .toDouble();
        if (k > 0) {
          shard = k;
          final centre = (
            (kx + 0.5) * cell,
            (ky + 0.5) * cell,
            (kz + 0.5) * cell,
          );
          final h = (
            _hash(kx, ky, kz + 1) - 0.5,
            _hash(kx, ky + 1, kz) - 0.5,
            _hash(kx + 1, ky, kz) - 0.5,
          );
          final axis = unit(add(h, (0.001, 0.001, 0.001)));
          final angle = k * (4 + 5 * seed);
          final ca = math.cos(angle), sa = math.sin(angle);
          P spin(P p) => add(
            add(mul(p, ca), mul(cross(axis, p), sa)),
            mul(axis, dot(axis, p) * (1 - ca)),
          );
          final away = mul(
            unit(add(centre, mul(h, 1.4))),
            k * (2.6 + 2.6 * seed),
          );
          for (var v = 0; v < 3; v++) {
            world[v] = add(add(centre, spin(sub(world[v], centre))), away);
            normal[v] = spin(normal[v]);
          }
        }
      }
      var nz = 0.0, z = 0.0;
      for (var v = 0; v < 3; v++) {
        normal[v] = view(normal[v]);
        nz += normal[v].$3;
      }
      // Faces turned away are never seen on a closed solid.
      if (!both && shard == 0 && nz < -0.6) continue;
      for (var v = 0; v < 3; v++) {
        var n = normal[v];
        if (n.$3 < 0 && (both || shard > 0)) n = mul(n, -1);
        final p = view(sub(world[v], box.centre));
        final s = project(p);
        z += p.$3;
        final at = used * 3 + v;
        xy[at * 2] = s.dx;
        xy[at * 2 + 1] = s.dy;
        top = math.min(top, s.dy);
        bottom = math.max(bottom, s.dy);
        if (locked) {
          colors[at] = _ghost(n);
          filled![at] = _filled(n);
        } else {
          final o = i + v * 3;
          colors[at] = _shade(
            look,
            n,
            (pos[o], pos[o + 1], pos[o + 2]),
            (world[v].$2 - box.low) / height,
            time,
            triangle,
            shard,
          );
        }
      }
      // Far first; a locked form has no inlays to keep on top.
      depth[used] = z / 3 + part.bias;
      used++;
    }
  }

  final order = List<int>.generate(used, (i) => i)
    ..sort((a, b) => depth[a].compareTo(depth[b]));
  ui.Vertices vertices(Int32List from) {
    final points = Float32List(used * 6);
    final paint = Int32List(used * 3);
    for (var i = 0; i < used; i++) {
      final s = order[i];
      points.setRange(i * 6, i * 6 + 6, xy, s * 6);
      paint.setRange(i * 3, i * 3 + 3, from, s * 3);
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, points, colors: paint);
  }

  void draw(Int32List from) {
    final mesh = vertices(from);
    canvas.drawVertices(mesh, BlendMode.dst, Paint());
    mesh.dispose();
  }

  if (!locked) {
    draw(colors);
    lights(front: true);
    _sparks(canvas, model, mid, scale, time, burst);
    return;
  }

  final bounds = Offset.zero & size;
  canvas.saveLayer(bounds, Paint()..color = const Color(0xF0FFFFFF));
  draw(colors);
  if (fill > 0) {
    // A sliver still shows that the light has started to rise.
    final level = bottom - (bottom - top) * (0.07 + 0.9 * fill.clamp(0.0, 1.0));
    double wave(double x) =>
        level +
        math.sin(x / size.width * 14 + time * 1.9) * size.height * 0.008;
    final surface = Path()..moveTo(0, wave(0));
    for (var i = 1; i <= 24; i++) {
      final x = size.width * i / 24;
      surface.lineTo(x, wave(x));
    }
    canvas
      ..save()
      ..clipPath(
        Path.from(surface)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
      );
    draw(filled!);
    canvas
      ..restore()
      ..drawPath(
        surface,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, size.shortestSide * 0.018)
          ..color = const Color(0xFFFFF4CC),
      );
  }
  canvas.restore();
}

void _sparks(
  Canvas canvas,
  TreasureModel model,
  Offset mid,
  double scale,
  double time,
  double burst,
) {
  final thrown = burst >= 0;
  final count = thrown ? model.sparks * 5 : model.sparks;
  final paint = Paint()
    ..blendMode = BlendMode.plus
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < count; i++) {
    final y = 1 - 2 * (i + 0.5) / count;
    final r = math.sqrt(1 - y * y);
    final a = i * 2.39996;
    final w = _hash(i, 3, 5);
    Offset at;
    double twinkle;
    if (thrown) {
      final out = (1 - math.exp(-burst * 3)) * (1.1 + 1.6 * w) * scale;
      at = mid.translate(
        math.cos(a) * r * out,
        -y * out + 0.22 * burst * burst * (0.4 + w) * scale,
      );
      twinkle =
          (0.35 + 0.65 * math.sin(burst * 7 + w * 40).abs()) *
          _smooth(3.0, 1.2, burst);
    } else {
      final k = model.sparkRadius * (0.75 + 0.4 * _hash(i, 1, 2)) * scale;
      at = mid.translate(
        math.cos(a) * r * k,
        -y * k * 0.85 - math.sin(time * 0.7 + w * 30) * 0.07 * scale,
      );
      twinkle =
          math.pow(math.max(0.0, math.sin(time * (0.9 + w) + w * 50)), 6) *
              0.9 +
          0.1;
    }
    final length = scale * (0.035 + 0.05 * w);
    paint
      ..color = model.sparkColor.withValues(alpha: twinkle.clamp(0.0, 1.0))
      ..strokeWidth = math.max(0.6, scale * 0.012);
    canvas
      ..drawLine(at.translate(-length, 0), at.translate(length, 0), paint)
      ..drawLine(at.translate(0, -length), at.translate(0, length), paint);
  }
}
