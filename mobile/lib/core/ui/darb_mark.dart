import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';

/// Geometric path medallion matching the Darb brand mark.
///
/// Usage: `DarbMark(size: 56, onDark: true)`
class DarbMark extends StatelessWidget {
  const DarbMark({
    this.size = 56,
    this.onDark = false,
    super.key,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final inverted =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final disc = inverted ? tokens.markDisc : tokens.lantern;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DarbMarkPainter(
            disc: disc,
            ring: tokens.gold,
            path: tokens.gold,
            inner: inverted
                ? tokens.gold.withValues(alpha: 0.10)
                : tokens.lantern.withValues(alpha: 0.08),
          ),
        ),
      ),
    );
  }
}

class _DarbMarkPainter extends CustomPainter {
  _DarbMarkPainter({
    required this.disc,
    required this.ring,
    required this.path,
    required this.inner,
  });

  final Color disc;
  final Color ring;
  final Color path;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 32;
    canvas.save();
    canvas.translate((size.width - 32 * s) / 2, (size.height - 32 * s) / 2);
    canvas.scale(s);

    canvas.drawCircle(const Offset(16, 16), 15, Paint()..color = disc);
    canvas.drawCircle(
      const Offset(16, 16),
      13.5,
      Paint()
        ..color = ring.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.drawCircle(const Offset(16, 16), 11, Paint()..color = inner);

    final arch = Path()
      ..moveTo(9, 21.5)
      ..cubicTo(12, 11.5, 20, 11.5, 23, 21.5);
    canvas.drawPath(
      arch,
      Paint()
        ..color = path
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    final lozenge = Path()
      ..moveTo(16, 9)
      ..lineTo(17.8, 12.2)
      ..lineTo(16, 15.4)
      ..lineTo(14.2, 12.2)
      ..close();
    canvas.drawPath(lozenge, Paint()..color = path.withValues(alpha: 0.95));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DarbMarkPainter oldDelegate) =>
      oldDelegate.disc != disc ||
      oldDelegate.ring != ring ||
      oldDelegate.path != path ||
      oldDelegate.inner != inner;
}

/// A single calligrapher's lozenge — the unit of the Darb path.
///
/// Usage: `Nuqta(size: 10, filled: true)`
class Nuqta extends StatelessWidget {
  const Nuqta({
    this.size = 10,
    this.color,
    this.filled = true,
    super.key,
  });

  final double size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final paint = color ?? tokens.gold;
    return SizedBox(
      width: size,
      height: size * 1.35,
      child: CustomPaint(
        painter: _NuqtaPainter(color: paint, filled: filled),
      ),
    );
  }
}

class _NuqtaPainter extends CustomPainter {
  _NuqtaPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final path = nuqtaPath(size);
    if (filled) {
      canvas.drawPath(path, Paint()..color = color);
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, size.shortestSide * 0.14)
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NuqtaPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}

/// Rhombus with very slightly softened pen-cut corners.
Path nuqtaPath(Size size) {
  final cx = size.width / 2;
  final cy = size.height / 2;
  final hw = size.width * 0.42;
  final hh = size.height * 0.46;
  const cut = 0.11;
  Offset p(double x, double y) => Offset(cx + x, cy + y);

  final top = p(0, -hh);
  final right = p(hw, 0);
  final bottom = p(0, hh);
  final left = p(-hw, 0);

  Offset along(Offset from, Offset to, double t) =>
      Offset(from.dx + (to.dx - from.dx) * t, from.dy + (to.dy - from.dy) * t);

  final path = Path()..moveTo(along(top, left, cut).dx, along(top, left, cut).dy);
  void corner(Offset prev, Offset corner, Offset next) {
    final a = along(corner, prev, cut);
    final b = along(corner, next, cut);
    path.lineTo(a.dx, a.dy);
    path.quadraticBezierTo(corner.dx, corner.dy, b.dx, b.dy);
  }

  corner(top, left, bottom);
  corner(left, bottom, right);
  corner(bottom, right, top);
  corner(right, top, left);
  path.close();
  return path;
}

/// Three nuqtas pulsing in sequence. Static when animations are disabled.
///
/// Usage: `NuqtaLoader(semanticsLabel: l10n.loadingLabel)`
class NuqtaLoader extends StatefulWidget {
  const NuqtaLoader({
    this.semanticsLabel,
    this.size = 10,
    this.color,
    super.key,
  });

  final String? semanticsLabel;
  final double size;
  final Color? color;

  @override
  State<NuqtaLoader> createState() => _NuqtaLoaderState();
}

class _NuqtaLoaderState extends State<NuqtaLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: DarbMotion.slow,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable = MediaQuery.disableAnimationsOf(context);
    if (disable) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final color = widget.color ?? tokens.gold;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: widget.semanticsLabel,
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) SizedBox(width: widget.size * 0.55),
                Opacity(
                  opacity: reduce
                      ? 0.85
                      : _pulse(_controller.value, i),
                  child: Nuqta(size: widget.size, color: color),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  double _pulse(double t, int index) {
    final phase = (t + index / 3) % 1.0;
    final wave = 0.5 - 0.5 * math.cos(phase * math.pi * 2);
    return 0.28 + 0.72 * wave;
  }
}

/// Progress counted in nuqtas along one shallow arch.
///
/// Usage: `NuqtaPath(total: 8, filled: 3, semanticsLabel: l10n.stepOf(3, 8))`
class NuqtaPath extends StatelessWidget {
  const NuqtaPath({
    required this.total,
    required this.filled,
    this.semanticsLabel,
    super.key,
  });

  final int total;
  final int filled;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final count = total.clamp(1, 30);
    final done = filled.clamp(0, count);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: semanticsLabel,
      value: '$done / $count',
      excludeSemantics: true,
      child: SizedBox(
        height: 36,
        width: double.infinity,
        child: CustomPaint(
          painter: _NuqtaPathPainter(
            total: count,
            filled: done,
            gold: tokens.gold,
            lantern: tokens.lantern,
            rest: tokens.outline,
            rtl: rtl,
          ),
        ),
      ),
    );
  }
}

class _NuqtaPathPainter extends CustomPainter {
  _NuqtaPathPainter({
    required this.total,
    required this.filled,
    required this.gold,
    required this.lantern,
    required this.rest,
    required this.rtl,
  });

  final int total;
  final int filled;
  final Color gold;
  final Color lantern;
  final Color rest;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = math.max(8.0, size.width * 0.04);
    final usable = math.max(1.0, size.width - pad * 2);
    final arch = math.min(14.0, size.height * 0.38);
    final nuqtaSize = (usable / math.max(total, 1) * 0.62).clamp(5.0, 11.0);

    Offset pointAt(int index) {
      final t = total == 1 ? 0.5 : index / (total - 1);
      final u = rtl ? 1 - t : t;
      final x = pad + usable * u;
      final y = size.height * 0.62 - arch * math.sin(u * math.pi);
      return Offset(x, y);
    }

    final stroke = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i < total; i++) {
      final p = pointAt(i);
      stroke.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      stroke,
      Paint()
        ..color = gold.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < total; i++) {
      final c = pointAt(i);
      canvas.save();
      canvas.translate(c.dx - nuqtaSize / 2, c.dy - nuqtaSize * 0.67);
      final box = Size(nuqtaSize, nuqtaSize * 1.35);
      if (i < filled) {
        canvas.drawPath(nuqtaPath(box), Paint()..color = gold);
      } else if (i == filled && filled < total) {
        canvas.drawPath(
          nuqtaPath(box),
          Paint()
            ..color = lantern
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      } else {
        canvas.drawPath(
          nuqtaPath(box),
          Paint()
            ..color = rest
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _NuqtaPathPainter oldDelegate) =>
      oldDelegate.total != total ||
      oldDelegate.filled != filled ||
      oldDelegate.gold != gold ||
      oldDelegate.lantern != lantern ||
      oldDelegate.rest != rest ||
      oldDelegate.rtl != rtl;
}
