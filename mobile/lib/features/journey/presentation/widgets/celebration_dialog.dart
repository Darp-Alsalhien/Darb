import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/celebration.dart';
import '../journey_labels.dart';

Future<void> showCelebration(BuildContext context, Celebration celebration) {
  HapticFeedback.mediumImpact();
  return showDialog<void>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => CelebrationDialog(celebration: celebration),
  );
}

class CelebrationDialog extends StatelessWidget {
  const CelebrationDialog({required this.celebration, super.key});

  final Celebration celebration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final lines = [
      if (celebration.juz != null) l10n.celebrationJuz(celebration.juz!),
      if (celebration.level != null) l10n.celebrationLevel(celebration.level!),
      for (final code in celebration.badges)
        l10n.celebrationBadge(badgeInfo(l10n, code).name),
    ];
    final lantern = Icon(Icons.auto_awesome, size: 48, color: tokens.gold);
    return AlertDialog(
      scrollable: true,
      icon: MediaQuery.disableAnimationsOf(context)
          ? lantern
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: DarbMotion.slow,
              curve: Curves.easeOutBack,
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: lantern,
            ),
      title: Text(l10n.celebrationTitle, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: DarbSpace.xs),
              child: Text(line, textAlign: TextAlign.center),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.celebrationContinue),
        ),
      ],
    );
  }
}
