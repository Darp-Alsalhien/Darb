import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../domain/entities/path_world.dart';
import 'worlds/worlds.dart';

export '../../domain/entities/path_world.dart';
export 'worlds/world_scene.dart' show StationState, stationStates;

/// The painted path: 30 stations in the chosen [world].
///
/// Layers move at different depths while the page scrolls or the picture is
/// dragged sideways. Only the motion layers repaint over time. With
/// animations disabled it is a still picture. Mirrored in RTL. Paints no text;
/// [semanticsLabel] carries the meaning.
class LivingPathView extends StatefulWidget {
  const LivingPathView({
    required this.memorizedJuz,
    required this.semanticsLabel,
    this.world = PathWorld.valley,
    this.streak = 0,
    this.aspectRatio = 0.8,
    this.preview = false,
    this.ceremony,
    super.key,
  });

  final int memorizedJuz;
  final String semanticsLabel;
  final PathWorld world;
  final int streak;

  /// Width over height.
  final double aspectRatio;

  /// A small still picture without its own semantics, for the picker.
  final bool preview;

  /// 0 to 1 while the station of the newest juz is being lit.
  final Animation<double>? ceremony;

  static const entryDuration = Duration(milliseconds: 1100);
  static const _loop = Duration(seconds: 16);

  @override
  State<LivingPathView> createState() => _LivingPathViewState();
}

/// Where a still picture stops the motion clock.
const _stillTime = 0.12;

class _LivingPathViewState extends State<LivingPathView>
    with TickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: LivingPathView.entryDuration,
  );
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: LivingPathView._loop,
    value: _stillTime,
  );

  /// Sideways drag, -1 to 1; springs back.
  late final AnimationController _drag = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: 0,
  );
  ScrollPosition? _scroll;
  ui.FragmentShader? _shader;
  String? _shaderAsset;
  var _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_sync);
      _scroll = scroll?..addListener(_sync);
    }
    _still = widget.preview || MediaQuery.disableAnimationsOf(context);
    _sync();
    // Before the first layout the picture cannot tell whether it is in view.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    _loadShader();
  }

  @override
  void didUpdateWidget(LivingPathView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _still = widget.preview || MediaQuery.disableAnimationsOf(context);
    _sync();
    _loadShader();
  }

  /// Runs the clocks only while motion is allowed and the picture is in view.
  void _sync() {
    if (!mounted) return;
    if (_still) {
      _entry.value = 1;
      _drag.value = 0;
      _clock
        ..stop()
        ..value = _stillTime;
      return;
    }
    if (_entry.value == 0 && !_entry.isAnimating) _entry.forward();
    if (!_inView()) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  bool _inView() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return true;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
  }

  Future<void> _loadShader() async {
    final asset = sceneFor(widget.world).shaderAsset;
    if (asset == _shaderAsset) return;
    _shaderAsset = asset;
    _shader?.dispose();
    _shader = null;
    if (asset == null) return;
    try {
      final program = await ui.FragmentProgram.fromAsset(asset);
      if (!mounted || _shaderAsset != asset) return;
      setState(() => _shader = program.fragmentShader());
    } catch (_) {
      // The world is complete without it.
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_sync);
    _entry.dispose();
    _clock.dispose();
    _drag.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final scene = sceneFor(widget.world);
    final data = SceneData(
      memorized: widget.memorizedJuz,
      streak: widget.streak,
      gold: tokens.heroGold,
    );

    Widget layer(CustomPainter painter) => RepaintBoundary(
      child: CustomPaint(painter: painter, size: Size.infinite),
    );
    Widget still(SceneDepth depth) =>
        layer(SceneLayerPainter(scene, data, depth, rtl: rtl));

    Widget picture = Stack(
      fit: StackFit.expand,
      children: [
        _parallax(1.0, still(SceneDepth.far)),
        if (scene.shaderAsset != null)
          _parallax(
            0.8,
            layer(AtmospherePainter(scene, data, _clock, _shader, rtl: rtl)),
          ),
        _parallax(0.55, still(SceneDepth.mid)),
        layer(
          TrailPainter(
            scene,
            data,
            _entry,
            rtl: rtl,
            ceremony: widget.ceremony,
          ),
        ),
        layer(
          MotionPainter(
            scene,
            data,
            _clock,
            rtl: rtl,
            ceremony: widget.ceremony,
          ),
        ),
        _parallax(-0.7, still(SceneDepth.near)),
      ],
    );

    // Arrival: the camera settles from close to the current station.
    if (!_still) {
      picture = AnimatedBuilder(
        animation: Listenable.merge([_entry, ?widget.ceremony]),
        child: picture,
        builder: (context, child) => LayoutBuilder(
          builder: (context, box) {
            final size = box.biggest;
            final index = (data.lit - 1).clamp(0, kStationCount - 1);
            var focus = scene.stations(size)[index];
            if (rtl) focus = Offset(size.width - focus.dx, focus.dy);
            final arrive = 1 - DarbMotion.curve.transform(_entry.value);
            var zoom = 1 + 0.14 * arrive;
            final c = widget.ceremony?.value;
            if (c != null) zoom += 0.55 * math.sin(math.pi * c);
            return Transform(
              transform: Matrix4.identity()
                ..translateByDouble(focus.dx, focus.dy, 0, 1)
                ..scaleByDouble(zoom, zoom, 1, 1)
                ..translateByDouble(-focus.dx, -focus.dy, 0, 1),
              child: child,
            );
          },
        ),
      );
    }

    Widget view = AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.preview ? DarbRadius.control : DarbRadius.card,
        ),
        child: picture,
      ),
    );
    if (widget.preview) return ExcludeSemantics(child: view);
    if (!_still) {
      view = GestureDetector(
        onHorizontalDragUpdate: (d) =>
            _drag.value += d.delta.dx / 120 * (rtl ? -1 : 1),
        onHorizontalDragEnd: (_) => _drag.animateTo(
          0,
          duration: DarbMotion.slow,
          curve: DarbMotion.curve,
        ),
        child: view,
      );
    }
    return Semantics(
      container: true,
      image: true,
      label: widget.semanticsLabel,
      child: ExcludeSemantics(child: view),
    );
  }

  /// Moves [child] by [depth] without repainting it.
  Widget _parallax(double depth, Widget child) {
    final framed = Positioned(
      left: -_bleed,
      top: -_bleed,
      right: -_bleed,
      bottom: -_bleed,
      child: _still
          ? child
          : AnimatedBuilder(
              animation: Listenable.merge([_drag, _entry, ?_scroll]),
              child: child,
              builder: (context, child) {
                final scroll = _scroll != null && _scroll!.hasPixels
                    ? (_scroll!.pixels * 0.05).clamp(0.0, _bleed)
                    : 0.0;
                final arrive = 1 - DarbMotion.curve.transform(_entry.value);
                final dy = (scroll - arrive * _bleed).clamp(-_bleed, _bleed);
                return Transform.translate(
                  offset: Offset(_drag.value * _bleed * depth, dy * depth),
                  child: child,
                );
              },
            ),
    );
    return Stack(clipBehavior: Clip.none, children: [framed]);
  }
}

/// How far parallax layers overhang the frame.
const _bleed = 20.0;

enum SceneDepth { far, mid, near }

/// Puts the canvas into the frame's coordinates, mirrored in RTL.
Size _enter(Canvas canvas, Size size, double bleed, bool rtl) {
  final inner = Size(size.width - 2 * bleed, size.height - 2 * bleed);
  canvas.translate(bleed, bleed);
  if (rtl) {
    canvas
      ..translate(inner.width, 0)
      ..scale(-1, 1);
  }
  return inner;
}

/// A still layer: sky, scenery or foreground.
class SceneLayerPainter extends CustomPainter {
  SceneLayerPainter(this.scene, this.data, this.depth, {required this.rtl});

  final WorldScene scene;
  final SceneData data;
  final SceneDepth depth;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = _enter(canvas, size, _bleed, rtl);
    switch (depth) {
      case SceneDepth.far:
        scene.paintFar(canvas, inner, data);
      case SceneDepth.mid:
        scene.paintMid(canvas, inner, data);
      case SceneDepth.near:
        scene.paintNear(canvas, inner, data);
    }
  }

  @override
  bool shouldRepaint(SceneLayerPainter old) =>
      old.scene.world != scene.world ||
      old.data != data ||
      old.rtl != rtl ||
      old.depth != depth;
}

/// The shader layer of a world.
class AtmospherePainter extends CustomPainter {
  AtmospherePainter(
    this.scene,
    this.data,
    this.clock,
    this.shader, {
    required this.rtl,
  }) : super(repaint: clock);

  final WorldScene scene;
  final SceneData data;
  final Animation<double> clock;
  final ui.FragmentShader? shader;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // Shader coordinates start at this canvas' origin, so no bleed offset.
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    scene.paintAtmosphere(canvas, size, data, clock.value, shader);
  }

  @override
  bool shouldRepaint(AtmospherePainter old) =>
      old.scene.world != scene.world ||
      old.data != data ||
      old.shader != shader ||
      old.rtl != rtl;
}

/// The trail and its stations. [entry] lights the reached ones in order.
class TrailPainter extends CustomPainter {
  TrailPainter(
    this.scene,
    this.data,
    this.entry, {
    required this.rtl,
    this.ceremony,
  }) : super(repaint: Listenable.merge([entry, ?ceremony]));

  final WorldScene scene;
  final SceneData data;
  final Animation<double> entry;
  final Animation<double>? ceremony;
  final bool rtl;

  List<StationState> get states => stationStates(data.memorized);

  /// How far station [index] has lit up, 0 to 1.
  double glowOf(int index) {
    if (states[index] != StationState.lit) return 0;
    final c = ceremony?.value;
    // The newest station waits for the ceremony to reach it.
    if (c != null && index == data.lit - 1) {
      return ((c - 0.25) / 0.3).clamp(0, 1).toDouble();
    }
    return (entry.value * (data.lit + 1) - index).clamp(0, 1).toDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _enter(canvas, size, 0, rtl);
    scene.paintTrail(canvas, size, data, states, [
      for (var i = 0; i < kStationCount; i++) glowOf(i),
    ]);
  }

  @override
  bool shouldRepaint(TrailPainter old) =>
      old.scene.world != scene.world ||
      old.data != data ||
      old.rtl != rtl ||
      old.entry != entry ||
      old.ceremony != ceremony;
}

/// Everything that moves: the world's particles, the ring on the next station,
/// the streak light and the ceremony burst.
class MotionPainter extends CustomPainter {
  MotionPainter(
    this.scene,
    this.data,
    this.clock, {
    required this.rtl,
    this.ceremony,
  }) : super(repaint: Listenable.merge([clock, ?ceremony]));

  final WorldScene scene;
  final SceneData data;
  final Animation<double> clock;
  final Animation<double>? ceremony;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    _enter(canvas, size, 0, rtl);
    final t = clock.value;
    final w = size.width;
    scene.paintMotion(canvas, size, data, t);
    final points = scene.stations(size);
    if (data.lit < kStationCount) {
      final next = points[data.lit];
      final wave = 0.5 + 0.5 * math.sin(t * math.pi * 2 * 10);
      final radius = w * (0.042 + 0.012 * wave);
      glowAt(canvas, next, radius * 1.8, data.gold, 0.16 + 0.22 * wave);
      canvas.drawCircle(
        next,
        radius,
        Paint()
          ..color = data.gold.withValues(alpha: 0.95 - 0.35 * wave)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
    _streakLight(canvas, size, points, t);
    final c = ceremony?.value;
    if (c != null && data.lit > 0) {
      _burst(canvas, size, points[data.lit - 1], c);
    }
  }

  /// A soft light that travels with the student; brighter the longer the
  /// streak.
  void _streakLight(Canvas canvas, Size size, List<Offset> points, double t) {
    if (data.streak <= 0) return;
    final w = size.width;
    final tier = data.streakTier;
    final at = points[data.lit.clamp(0, kStationCount - 1)];
    final a = t * math.pi * 2 * 3;
    final c =
        at +
        Offset(math.cos(a) * w * 0.07, math.sin(a * 2) * w * 0.02 - w * 0.085);
    glowAt(
      canvas,
      c,
      w * (0.035 + 0.018 * tier),
      data.gold,
      0.35 + 0.13 * tier,
    );
    glowAt(
      canvas,
      c,
      w * (0.014 + 0.003 * tier),
      Colors.white,
      0.6 + 0.1 * tier,
    );
    paintParticles(canvas, [
      for (var i = 1; i <= tier * 3; i++)
        (
          at:
              at +
              Offset(
                math.cos(a - i * 0.22) * w * 0.07,
                math.sin((a - i * 0.22) * 2) * w * 0.02 - w * 0.085,
              ),
          radius: w * 0.012 * (1 - i / 14),
          color: data.gold.withValues(alpha: 0.8 * (1 - i / 14)),
        ),
    ]);
  }

  void _burst(Canvas canvas, Size size, Offset at, double c) {
    if (c < 0.25) return;
    final k = (c - 0.25) / 0.75;
    final w = size.width;
    final fade = (1 - k).clamp(0.0, 1.0);
    glowAt(canvas, at, w * (0.1 + 0.3 * k), data.gold, 0.8 * fade);
    final ray = Paint()..color = data.gold.withValues(alpha: 0.35 * fade);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + k * 0.6;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy)
          ..lineTo(
            at.dx + math.cos(a) * w * 0.5 * k,
            at.dy + math.sin(a) * w * 0.5 * k,
          )
          ..lineTo(
            at.dx + math.cos(a + 0.14) * w * 0.5 * k,
            at.dy + math.sin(a + 0.14) * w * 0.5 * k,
          )
          ..close(),
        ray,
      );
    }
    canvas.drawCircle(
      at,
      w * 0.45 * k,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * fade + 0.5
        ..color = Colors.white.withValues(alpha: fade),
    );
    final random = math.Random(13);
    paintParticles(canvas, [
      for (var i = 0; i < 90; i++)
        () {
          final a = random.nextDouble() * math.pi * 2;
          final speed = w * (0.12 + random.nextDouble() * 0.45);
          return (
            at:
                at +
                Offset(math.cos(a), math.sin(a)) * speed * k +
                Offset(0, w * 0.18 * k * k),
            radius: w * 0.012 * (0.5 + random.nextDouble()),
            color: (i.isEven ? data.gold : Colors.white).withValues(
              alpha: fade,
            ),
          );
        }(),
    ]);
  }

  @override
  bool shouldRepaint(MotionPainter old) =>
      old.scene.world != scene.world ||
      old.data != data ||
      old.rtl != rtl ||
      old.ceremony != ceremony;
}
