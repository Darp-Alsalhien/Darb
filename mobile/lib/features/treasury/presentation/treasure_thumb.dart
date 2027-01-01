import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../render/renderer.dart';

/// Still pictures, painted once and kept.
final _pictures = <(String, int, int), ui.Image>{};
const _kept = 96;

/// Picture of [code] at [side] pixels. [step] is the fill of a locked form in
/// twentieths, or -1 when earned. The caller owns the returned handle.
ui.Image treasurePicture(String code, {required int side, int step = -1}) {
  final key = (code, step, side);
  var image = _pictures.remove(key);
  if (image == null) {
    // Painted at twice the size and scaled down, so edges stay smooth.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size.square(side * 2);
    canvas.clipRect(Offset.zero & size);
    paintTile(canvas, Offset.zero & size, code, locked: step >= 0);
    paintTreasure(canvas, size, code: code, fill: step < 0 ? null : step / 20);
    final picture = recorder.endRecording();
    final large = picture.toImageSync(side * 2, side * 2);
    picture.dispose();
    final shrink = ui.PictureRecorder();
    Canvas(shrink).drawImageRect(
      large,
      Offset.zero & size,
      Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final small = shrink.endRecording();
    image = small.toImageSync(side, side);
    small.dispose();
    large.dispose();
  }
  _pictures[key] = image;
  if (_pictures.length > _kept) {
    _pictures.remove(_pictures.keys.first)!.dispose();
  }
  return image.clone();
}

bool _isPainted((String, int, int) key) => _pictures.containsKey(key);

/// New pictures painted in one frame; the rest wait for the next ones.
const _perFrame = 2;
final _waiting = <VoidCallback>[];
var _scheduled = false;

void _paintLater(VoidCallback job) {
  _waiting.add(job);
  _schedule();
}

void _schedule() {
  if (_scheduled) return;
  _scheduled = true;
  SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      _scheduled = false;
      var painted = 0;
      while (painted < _perFrame && _waiting.isNotEmpty) {
        final before = _pictures.length;
        _waiting.removeAt(0)();
        // A job whose thumbnail is gone costs nothing.
        if (_pictures.length != before) painted++;
      }
      if (_waiting.isNotEmpty) _schedule();
    })
    ..scheduleFrame();
}

/// Fill of a locked treasure in twentieths.
int fillStep(int progress, int target) =>
    target <= 0 ? 0 : (progress.clamp(0, target) / target * 20).round();

/// A still treasure in its tile. It never animates and carries no semantics;
/// whoever shows it says what it is.
class TreasureThumb extends StatefulWidget {
  const TreasureThumb({
    required this.code,
    required this.size,
    this.earned = true,
    this.progress = 0,
    this.target = 1,
    super.key,
  });

  final String code;
  final double size;
  final bool earned;
  final int progress;
  final int target;

  @override
  State<TreasureThumb> createState() => _TreasureThumbState();
}

class _TreasureThumbState extends State<TreasureThumb> {
  ui.Image? _image;
  (String, int, int)? _wanted;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  void _show((String, int, int) key) {
    _image?.dispose();
    _image = treasurePicture(key.$1, step: key.$2, side: key.$3);
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final wanted = (
      widget.code,
      widget.earned ? -1 : fillStep(widget.progress, widget.target),
      (widget.size * dpr).round(),
    );
    if (wanted != _wanted) {
      _wanted = wanted;
      if (_isPainted(wanted)) {
        _show(wanted);
      } else {
        // Until then the earlier picture, or an empty tile of the same size.
        _paintLater(() {
          if (!mounted || _wanted != wanted) return;
          setState(() => _show(wanted));
        });
      }
    }
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            widget.size < 64 ? DarbRadius.control : DarbRadius.card,
          ),
          child: SizedBox.square(
            dimension: widget.size,
            child: _image == null
                ? ColoredBox(color: AppThemeTokens.of(context).sunken)
                : RawImage(
                    image: _image,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  ),
          ),
        ),
      ),
    );
  }
}
