import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../render/renderer.dart';
import 'treasure_labels.dart';

const kUnlockDuration = Duration(milliseconds: 3800);

/// The new treasure assembles from its pieces. Tap to skip. Does nothing when
/// animations are disabled.
Future<void> showUnlockCeremony(BuildContext context, String code) async {
  if (MediaQuery.disableAnimationsOf(context)) return;
  await showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    transitionDuration: DarbMotion.fast,
    pageBuilder: (_, _, _) => UnlockCeremony(code: code),
  );
}

class UnlockCeremony extends StatefulWidget {
  const UnlockCeremony({required this.code, super.key});

  final String code;

  @override
  State<UnlockCeremony> createState() => _UnlockCeremonyState();
}

class _UnlockCeremonyState extends State<UnlockCeremony>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: kUnlockDuration,
  );
  var _closed = false;
  var _joined = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    _controller
      ..addListener(() {
        if (!_joined && _controller.value >= UnlockPainter.join) {
          _joined = true;
          HapticFeedback.heavyImpact();
          setState(() {});
        }
      })
      ..forward().whenComplete(_close);
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = treasureName(l10n, widget.code);
    return Semantics(
      button: true,
      liveRegion: true,
      label: '${l10n.treasureUnlockTitle}. $name. ${l10n.treasureUnlockSkip}',
      onTap: _close,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        child: ExcludeSemantics(
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: UnlockPainter(widget.code, _controller),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(DarbSpace.pageGutter),
                    child: AnimatedOpacity(
                      opacity: _joined ? 1 : 0,
                      duration: DarbMotion.normal,
                      child: DefaultTextStyle(
                        style: text.bodyMedium!.copyWith(color: Colors.white70),
                        textAlign: TextAlign.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.treasureUnlockTitle),
                            const SizedBox(height: DarbSpace.xxs),
                            Text(
                              name,
                              style: text.headlineMedium?.copyWith(
                                color: const Color(0xFFFFF0C4),
                              ),
                            ),
                            const SizedBox(height: DarbSpace.sm),
                            Text(l10n.treasureUnlockSkip),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UnlockPainter extends CustomPainter {
  UnlockPainter(this.code, this.progress) : super(repaint: progress);

  /// The moment the pieces have joined.
  static const join = 0.5;

  final String code;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final v = progress.value;
    final seconds = v * kUnlockDuration.inMilliseconds / 1000;
    final since = (v - join) * kUnlockDuration.inMilliseconds / 1000;
    final centre = Offset(size.width / 2, size.height * 0.42);
    final side = size.shortestSide;
    final (colour, _) = tileColors(code);
    canvas.drawCircle(
      centre,
      side * 0.7,
      Paint()
        ..shader = RadialGradient(colors: [colour, colour.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: centre, radius: side * 0.7)),
    );
    final area = Rect.fromCenter(center: centre, width: side, height: side);
    canvas
      ..save()
      ..translate(area.left, area.top);
    paintTreasure(
      canvas,
      area.size,
      code: code,
      assemble: (v / join).clamp(0.0, 1.0),
      time: kStillTime + seconds * 0.6,
      yaw: kStillYaw + (1 - (v / join).clamp(0.0, 1.0)) * 1.4,
      burst: since >= 0 ? since : -1,
      fit: 0.62,
    );
    canvas.restore();
    // A short flash and a ring as the pieces meet.
    if (since > 0 && since < 0.9) {
      final k = since / 0.9;
      canvas
        ..drawCircle(
          centre,
          side * 0.5,
          Paint()
            ..blendMode = BlendMode.plus
            ..color = const Color(0xFFFFE9B0)
                .withValues(alpha: 0.5 * (1 - k) * (1 - k) * (1 - k)),
        )
        ..drawCircle(
          centre,
          side * (0.2 + 0.6 * k),
          Paint()
            ..blendMode = BlendMode.plus
            ..style = PaintingStyle.stroke
            ..strokeWidth = side * 0.02 * (1 - k)
            ..color = const Color(0xFFFFE9B0).withValues(alpha: 1 - k),
        );
    }
  }

  @override
  bool shouldRepaint(UnlockPainter old) => old.code != code;
}
