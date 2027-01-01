import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import 'living_path_view.dart';

const kCeremonyDuration = Duration(milliseconds: 3600);

/// Lights the station of the newest juz over the whole screen. Tap to skip.
/// Does nothing when animations are disabled.
Future<void> showLightingCeremony(
  BuildContext context, {
  required int juz,
  required PathWorld world,
  required int streak,
}) async {
  if (MediaQuery.disableAnimationsOf(context)) return;
  await showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    transitionDuration: DarbMotion.normal,
    pageBuilder: (_, _, _) =>
        LightingCeremony(juz: juz, world: world, streak: streak),
  );
}

class LightingCeremony extends StatefulWidget {
  const LightingCeremony({
    required this.juz,
    required this.world,
    required this.streak,
    super.key,
  });

  final int juz;
  final PathWorld world;
  final int streak;

  @override
  State<LightingCeremony> createState() => _LightingCeremonyState();
}

class _LightingCeremonyState extends State<LightingCeremony>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: kCeremonyDuration,
  );
  var _closed = false;
  var _burst = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    _controller
      ..addListener(() {
        if (!_burst && _controller.value >= 0.3) {
          _burst = true;
          HapticFeedback.heavyImpact();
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
    final label = l10n.celebrationJuz(widget.juz);
    return Semantics(
      button: true,
      label: '$label. ${l10n.ceremonySkip}',
      onTap: _close,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(DarbSpace.pageGutter),
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.titleLarge!
                  .copyWith(color: Colors.white),
              textAlign: TextAlign.center,
              child: ExcludeSemantics(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: LivingPathView(
                        memorizedJuz: widget.juz,
                        semanticsLabel: label,
                        world: widget.world,
                        streak: widget.streak,
                        ceremony: _controller,
                      ),
                    ),
                    const SizedBox(height: DarbSpace.md),
                    Text(label),
                    const SizedBox(height: DarbSpace.xs),
                    Text(
                      l10n.ceremonySkip,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
