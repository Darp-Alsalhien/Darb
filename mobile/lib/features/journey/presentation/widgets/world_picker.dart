import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import 'living_path_view.dart';

({String name, String about}) worldInfo(AppLocalizations l10n, PathWorld w) {
  return switch (w) {
    PathWorld.valley => (name: l10n.worldValley, about: l10n.worldValleyAbout),
    PathWorld.stars => (name: l10n.worldStars, about: l10n.worldStarsAbout),
    PathWorld.garden => (name: l10n.worldGarden, about: l10n.worldGardenAbout),
    PathWorld.sea => (name: l10n.worldSea, about: l10n.worldSeaAbout),
    PathWorld.summit => (name: l10n.worldSummit, about: l10n.worldSummitAbout),
  };
}

/// How far the preview paths are lit, enough to show what each world grows.
const _previewJuz = 18;

/// Five cards, one per world. All are free to choose from the first day.
class WorldPicker extends StatelessWidget {
  const WorldPicker({required this.value, required this.onChanged, super.key});

  final PathWorld value;
  final ValueChanged<PathWorld> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = box.maxWidth >= 520 ? 3 : (scale > 1.3 ? 1 : 2);
        final width = (box.maxWidth - DarbSpace.sm * (columns - 1)) / columns;
        // The last card takes what is left of its row, with a wider picture at
        // the same height as its neighbours.
        final spare = columns - (PathWorld.values.length - 1) % columns;
        final lastWidth = width * spare + DarbSpace.sm * (spare - 1);
        final inset = DarbSpace.xs * 2;
        final wideAspect = (lastWidth - inset) / (width - inset) * 0.8;
        return Wrap(
          spacing: DarbSpace.sm,
          runSpacing: DarbSpace.sm,
          children: [
            for (final world in PathWorld.values)
              SizedBox(
                width: world == PathWorld.values.last ? lastWidth : width,
                child: _WorldCard(
                  aspectRatio: world == PathWorld.values.last
                      ? wideAspect
                      : 0.8,
                  world: world,
                  info: worldInfo(l10n, world),
                  selected: world == value,
                  onTap: () => onChanged(world),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({
    required this.world,
    required this.info,
    required this.selected,
    required this.onTap,
    required this.aspectRatio,
  });

  final double aspectRatio;
  final PathWorld world;
  final ({String name, String about}) info;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DarbRadius.control);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label: '${info.name}. ${info.about}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? tokens.sunken : tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? tokens.lantern : tokens.surfaceBorder,
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DarbSpace.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LivingPathView(
                  memorizedJuz: _previewJuz,
                  semanticsLabel: info.name,
                  world: world,
                  preview: true,
                  aspectRatio: aspectRatio,
                ),
                const SizedBox(height: DarbSpace.xs),
                Row(
                  children: [
                    Expanded(child: Text(info.name, style: text.titleSmall)),
                    if (selected)
                      Icon(Icons.check_circle, size: 20, color: tokens.lantern),
                  ],
                ),
                Text(
                  info.about,
                  style: text.bodySmall?.copyWith(color: tokens.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
