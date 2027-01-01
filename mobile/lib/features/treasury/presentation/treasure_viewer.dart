import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/domain/entities/journey.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../render/renderer.dart';
import 'treasure_labels.dart';

/// Opens one badge large, to turn by hand.
Future<void> showTreasureViewer(BuildContext context, JourneyBadge badge) {
  final l10n = AppLocalizations.of(context);
  return _show(
    context,
    TreasureViewer(
      code: badge.code,
      name: treasureName(l10n, badge.code),
      how: treasureHow(l10n, badge.code),
      badge: badge,
    ),
  );
}

/// The same view for a teacher's award, which has no progress.
Future<void> showAwardViewer(
  BuildContext context, {
  required String code,
  required String name,
}) {
  final l10n = AppLocalizations.of(context);
  return _show(
    context,
    TreasureViewer(code: code, name: name, how: treasureHow(l10n, code)),
  );
}

Future<void> _show(BuildContext context, Widget viewer) => showDialog<void>(
  context: context,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (_) => Dialog.fullscreen(child: viewer),
);

class TreasureViewer extends StatelessWidget {
  const TreasureViewer({
    required this.code,
    required this.name,
    required this.how,
    this.badge,
    super.key,
  });

  final String code;
  final String name;
  final String how;
  final JourneyBadge? badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final badge = this.badge;
    final locked = badge != null && !badge.earned;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final side = [
            box.maxWidth - DarbSpace.pageGutter * 2,
            box.maxHeight * 0.58,
          ].reduce((a, b) => a < b ? a : b);
          return Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              // Outside the scroll view, so that dragging turns the object.
              SizedBox.square(
                dimension: side,
                child: Semantics(
                  image: true,
                  label: badge == null ? name : treasureSemantics(l10n, badge),
                  child: TreasureStage(
                    code: code,
                    fill: locked
                        ? (badge.target == 0
                              ? 0
                              : (badge.progress / badge.target).clamp(0.0, 1.0))
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(DarbSpace.pageGutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        name,
                        style: text.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      if (how.isNotEmpty) ...[
                        const SizedBox(height: DarbSpace.xs),
                        Text(
                          how,
                          style: text.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: DarbSpace.md),
                      if (locked) ...[
                        JourneyBar(
                          value: badge.target == 0
                              ? 0
                              : badge.progress.clamp(0, badge.target) /
                                    badge.target,
                        ),
                        const SizedBox(height: DarbSpace.xxs),
                        Text(
                          l10n.stepOf(
                            badge.progress.clamp(0, badge.target),
                            badge.target,
                          ),
                          style: text.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          treasureNext(l10n, badge),
                          style: text.bodyMedium?.copyWith(
                            color: tokens.goldInk,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ] else if (badge != null)
                        Text(
                          l10n.journeyBadgeEarned,
                          style: text.titleSmall?.copyWith(
                            color: tokens.success,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      const SizedBox(height: DarbSpace.sm),
                      Text(
                        l10n.treasureTurnHint,
                        style: text.bodySmall?.copyWith(color: tokens.muted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A live treasure: it sways on its own and turns when dragged. With
/// animations disabled it stays still until a finger moves it.
class TreasureStage extends StatefulWidget {
  const TreasureStage({required this.code, this.fill, super.key});

  final String code;

  /// Null when earned.
  final double? fill;

  @override
  State<TreasureStage> createState() => _TreasureStageState();
}

class _TreasureStageState extends State<TreasureStage>
    with SingleTickerProviderStateMixin {
  /// Seconds, so that the motion never jumps back.
  late final AnimationController _clock = AnimationController.unbounded(
    vsync: this,
    value: kStillTime,
  );
  final _turn = ValueNotifier<Offset>(const Offset(kStillYaw, kPitch));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock
        ..stop()
        ..value = kStillTime;
    } else if (!_clock.isAnimating) {
      _clock.animateTo(
        kStillTime + 36000,
        duration: const Duration(seconds: 36000),
      );
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => _turn.value = Offset(
        _turn.value.dx + d.delta.dx * 0.012,
        (_turn.value.dy + d.delta.dy * 0.006).clamp(-0.2, 0.85),
      ),
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(DarbRadius.card),
          child: CustomPaint(
            size: Size.infinite,
            painter: TreasurePainter(
              code: widget.code,
              fill: widget.fill,
              clock: _clock,
              turn: _turn,
            ),
          ),
        ),
      ),
    );
  }
}

class TreasurePainter extends CustomPainter {
  TreasurePainter({
    required this.code,
    required this.fill,
    required this.clock,
    required this.turn,
  }) : super(repaint: Listenable.merge([clock, turn]));

  final String code;
  final double? fill;
  final Animation<double> clock;
  final ValueNotifier<Offset> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    paintTile(canvas, Offset.zero & size, code, locked: fill != null);
    paintTreasure(
      canvas,
      size,
      code: code,
      fill: fill,
      time: t,
      // Sways around where the finger left it.
      yaw: turn.value.dx + 0.3 * math.sin((t - kStillTime) * 0.55),
      pitch: turn.value.dy,
    );
  }

  @override
  bool shouldRepaint(TreasurePainter old) =>
      old.code != code || old.fill != fill;
}
