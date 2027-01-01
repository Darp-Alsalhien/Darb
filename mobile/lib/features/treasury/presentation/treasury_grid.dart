import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_text_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/domain/entities/journey.dart';
import '../domain/treasure.dart';
import 'treasure_labels.dart';
import 'treasure_thumb.dart';
import 'treasure_viewer.dart';

/// All badges, grouped by family. Still pictures; a tap opens the viewer.
class TreasuryGrid extends StatelessWidget {
  const TreasuryGrid({required this.badges, super.key});

  final List<JourneyBadge> badges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final byCode = {for (final badge in badges) badge.code: badge};
    // Known codes in the app's own order, then whatever else the server sent.
    final ordered = [
      for (final code in kBadgeCodes) ?byCode[code],
      for (final badge in badges)
        if (!kBadgeCodes.contains(badge.code)) badge,
    ];
    final families = {for (final badge in ordered) familyOf(badge.code)};
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = scale > 1.3 || box.maxWidth < 250
            ? 2
            : (box.maxWidth >= 520 ? 5 : 3);
        final width = ((box.maxWidth - DarbSpace.sm * (columns - 1)) / columns)
            .floorToDouble();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final family in families) ...[
              Padding(
                padding: const EdgeInsets.only(
                  top: DarbSpace.sm,
                  bottom: DarbSpace.xs,
                ),
                child: Semantics(
                  header: true,
                  child: Text(familyName(l10n, family), style: text.titleSmall),
                ),
              ),
              Wrap(
                spacing: DarbSpace.sm,
                runSpacing: DarbSpace.sm,
                children: [
                  for (final badge in ordered)
                    if (familyOf(badge.code) == family)
                      SizedBox(
                        width: width,
                        child: TreasureTile(badge: badge, size: width),
                      ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class TreasureTile extends StatelessWidget {
  const TreasureTile({required this.badge, required this.size, super.key});

  final JourneyBadge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    void open() => showTreasureViewer(context, badge);
    return Semantics(
      button: true,
      label: treasureSemantics(l10n, badge),
      onTap: open,
      excludeSemantics: true,
      child: InkWell(
        onTap: open,
        borderRadius: BorderRadius.circular(DarbRadius.card),
        child: Column(
          children: [
            TreasureThumb(
              code: badge.code,
              size: size,
              earned: badge.earned,
              progress: badge.progress,
              target: badge.target,
            ),
            const SizedBox(height: DarbSpace.xxs),
            _TileName(treasureName(l10n, badge.code), width: size),
            if (badge.earned)
              Icon(Icons.check_circle, size: 16, color: tokens.success)
            else
              Text(
                l10n.stepOf(
                  badge.progress.clamp(0, badge.target),
                  badge.target,
                ),
                style: text.labelSmall?.copyWith(color: tokens.muted),
              ),
          ],
        ),
      ),
    );
  }
}

/// A badge name. It gets smaller only when one of its words is wider than the
/// tile, so that no word is cut in two.
class _TileName extends StatelessWidget {
  const _TileName(this.name, {required this.width});

  final String name;
  final double width;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall ?? const TextStyle();
    final longest = darbLongestWordWidth(
      text: name,
      style: style,
      direction: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    return Text(
      name,
      style: longest < width
          ? style
          : style.copyWith(
              fontSize: (style.fontSize ?? 12) * (width - 1) / longest,
            ),
      textAlign: TextAlign.center,
    );
  }
}
