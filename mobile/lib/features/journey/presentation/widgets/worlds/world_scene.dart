import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/path_world.dart';

enum StationState { lit, next, dim }

const kStationCount = 30;

/// State of each of the 30 stations for [memorized] juz.
List<StationState> stationStates(int memorized) {
  final lit = memorized.clamp(0, kStationCount);
  return [
    for (var i = 0; i < kStationCount; i++)
      i < lit
          ? StationState.lit
          : i == lit
          ? StationState.next
          : StationState.dim,
  ];
}

/// What the scenery depends on.
@immutable
class SceneData {
  const SceneData({
    required this.memorized,
    required this.streak,
    required this.gold,
  });

  final int memorized;
  final int streak;

  /// Theme gold, so the worlds belong to the active theme.
  final Color gold;

  int get lit => memorized.clamp(0, kStationCount);

  /// Scenery step: 0 to 6, one per five juz.
  int get milestone => lit ~/ 5;

  /// Strength of the streak light: 0 to 4 at streaks of 3, 7, 14 and 30.
  int get streakTier => streak >= 30
      ? 4
      : streak >= 14
      ? 3
      : streak >= 7
      ? 2
      : streak >= 3
      ? 1
      : 0;

  @override
  bool operator ==(Object other) =>
      other is SceneData &&
      other.memorized == memorized &&
      other.streak == streak &&
      other.gold == gold;

  @override
  int get hashCode => Object.hash(memorized, streak, gold);
}

/// One world: its own path, stations, scenery and motion.
///
/// Painters draw left-to-right; the host mirrors the canvas for RTL.
/// [paintFar], [paintMid] and [paintNear] are still pictures on separate
/// parallax layers. Only [paintAtmosphere] and [paintMotion] depend on time:
/// [t] runs 0 to 1 and every motion must loop seamlessly over it.
abstract class WorldScene {
  const WorldScene();

  PathWorld get world;

  /// Control points in unit coordinates, first juz first.
  List<Offset> get route;

  /// Path through [route]; smooth unless a world overrides it.
  Path trail(Size size) {
    Offset at(int i) {
      final p = route[i.clamp(0, route.length - 1)];
      return Offset(p.dx * size.width, p.dy * size.height);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 0; i < route.length - 1; i++) {
      final a = at(i) + (at(i + 1) - at(i - 1)) / 6;
      final b = at(i + 1) - (at(i + 2) - at(i)) / 6;
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, at(i + 1).dx, at(i + 1).dy);
    }
    return path;
  }

  /// Station centres, evenly spaced along [trail].
  List<Offset> stations(Size size) {
    final metric = trail(size).computeMetrics().first;
    return [
      for (var i = 0; i < kStationCount; i++)
        metric
            .getTangentForOffset(metric.length * i / (kStationCount - 1))!
            .position,
    ];
  }

  void paintFar(Canvas canvas, Size size, SceneData data);

  void paintMid(Canvas canvas, Size size, SceneData data) {}

  void paintNear(Canvas canvas, Size size, SceneData data) {}

  /// Trail and stations. [glow] is how far each lit station has lit up.
  void paintTrail(
    Canvas canvas,
    Size size,
    SceneData data,
    List<StationState> states,
    List<double> glow,
  );

  /// Shader asset drawn between the far and mid layers, if any.
  String? get shaderAsset => null;

  void paintAtmosphere(
    Canvas canvas,
    Size size,
    SceneData data,
    double t,
    ui.FragmentShader? shader,
  ) {}

  void paintMotion(Canvas canvas, Size size, SceneData data, double t);
}

// ---- shared brush work -----------------------------------------------------

/// A radial gradient, cheaper than a blur.
void glowAt(Canvas canvas, Offset c, double radius, Color color, double alpha) {
  if (alpha <= 0 || radius <= 0) return;
  canvas.drawCircle(
    c,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(c, radius, [
        color.withValues(alpha: alpha.clamp(0, 1).toDouble()),
        color.withValues(alpha: 0),
      ]),
  );
}

/// Vertical gradient over the whole picture, including the parallax bleed.
void paintSky(
  Canvas canvas,
  Size size,
  List<Color> colors, [
  List<double>? stops,
]) {
  canvas.drawRect(
    (Offset.zero & size).inflate(24),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        colors,
        stops ??
            [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
      ),
  );
}

/// Small still stars.
void paintStars(
  Canvas canvas,
  Size size,
  int count,
  Color color, {
  double height = 0.45,
  int seed = 7,
  double width = 1.6,
}) {
  final random = math.Random(seed);
  final points = Float32List(count * 2);
  for (var i = 0; i < count; i++) {
    points[i * 2] = random.nextDouble() * size.width;
    points[i * 2 + 1] = random.nextDouble() * size.height * height;
  }
  canvas.drawRawPoints(
    ui.PointMode.points,
    points,
    Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width,
  );
}

/// Geometric star with [points] tips, the root of the Islamic patterns here.
Path starPath(
  Offset c,
  double outer,
  int points, {
  double inner = 0.55,
  double turn = 0,
}) {
  final path = Path();
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : outer * inner;
    final a = turn - math.pi / 2 + i * math.pi / points;
    final p = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// Pointed arch standing on [base] (its bottom centre).
Path archPath(Offset base, double width, double height) {
  final half = width / 2;
  final shoulder = base.dy - height * 0.55;
  final apex = base.dy - height;
  return Path()
    ..moveTo(base.dx - half, base.dy)
    ..lineTo(base.dx - half, shoulder)
    ..quadraticBezierTo(base.dx - half, apex + height * 0.14, base.dx, apex)
    ..quadraticBezierTo(
      base.dx + half,
      apex + height * 0.14,
      base.dx + half,
      shoulder,
    )
    ..lineTo(base.dx + half, base.dy)
    ..close();
}

ui.Image? _sprite;

/// Soft white dot shared by every particle field.
ui.Image _dot() {
  final cached = _sprite;
  if (cached != null) return cached;
  final recorder = ui.PictureRecorder();
  glowAt(Canvas(recorder), const Offset(16, 16), 16, Colors.white, 1);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(32, 32);
  picture.dispose();
  return _sprite = image;
}

/// One particle: centre, radius and colour.
typedef Particle = ({Offset at, double radius, Color color});

/// All particles in a single draw call.
void paintParticles(Canvas canvas, List<Particle> particles) {
  if (particles.isEmpty) return;
  final image = _dot();
  canvas.drawAtlas(
    image,
    [
      for (final p in particles)
        RSTransform.fromComponents(
          rotation: 0,
          scale: p.radius / 16,
          anchorX: 16,
          anchorY: 16,
          translateX: p.at.dx,
          translateY: p.at.dy,
        ),
    ],
    [for (final _ in particles) const Rect.fromLTWH(0, 0, 32, 32)],
    [for (final p in particles) p.color],
    BlendMode.modulate,
    null,
    Paint(),
  );
}

/// Drifting, twinkling particles inside [area]. [rise] loops upwards per cycle
/// and must be a whole number.
List<Particle> drift(
  Rect area,
  int count,
  double t,
  Color color, {
  int seed = 3,
  double radius = 4,
  double sway = 10,
  int rise = 0,
  double alpha = 0.9,
}) {
  final random = math.Random(seed);
  return [
    for (var i = 0; i < count; i++)
      () {
        final x = random.nextDouble();
        final y = random.nextDouble();
        final phase = random.nextDouble() * math.pi * 2;
        final size = radius * (0.6 + random.nextDouble() * 0.8);
        final turns = 1 + random.nextInt(3);
        final a = t * math.pi * 2 * turns + phase;
        final dy = (y - t * rise) % 1.0;
        return (
          at: Offset(
            area.left + x * area.width + math.cos(a) * sway,
            area.top + dy * area.height + math.sin(a) * sway * 0.6,
          ),
          radius: size,
          color: color.withValues(
            alpha: alpha * (0.55 + 0.45 * math.sin(a * 2)),
          ),
        );
      }(),
  ];
}
