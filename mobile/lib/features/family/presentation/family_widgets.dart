import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import 'family_cubit.dart';

/// "Could not load" with a retry, inside whatever section failed.
class RetryNote extends StatelessWidget {
  const RetryNote({required this.onRetry, this.message, super.key});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message ?? l10n.loadFailed),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ),
      ],
    );
  }
}

/// A titled card for one section: loading, failed, empty or filled.
class LoadablePanel<T> extends StatelessWidget {
  const LoadablePanel({
    required this.title,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.subtitle,
    this.isEmpty,
    this.empty,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Loadable<T> value;
  final VoidCallback onRetry;
  final List<Widget> Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final data = value.data;
    final muted = AppThemeTokens.of(context).muted;
    return JourneyPanel(
      title: title,
      subtitle: subtitle,
      children: [
        if (value.failed) RetryNote(onRetry: onRetry),
        if (data == null) ...[
          if (!value.failed)
            const Padding(
              padding: EdgeInsets.all(DarbSpace.sm),
              child: Center(child: NuqtaLoader()),
            ),
        ] else if (empty != null && (isEmpty?.call(data) ?? false))
          Text(
            empty!,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: muted),
          )
        else
          ...builder(data),
      ],
    );
  }
}

/// A value under its name; side by side they wrap, and never clip.
class Figure extends StatelessWidget {
  const Figure({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DarbSpace.sm,
          vertical: DarbSpace.xs,
        ),
        decoration: BoxDecoration(
          color: tokens.sunken,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: text.titleLarge),
            Text(label, style: text.bodySmall?.copyWith(color: tokens.muted)),
          ],
        ),
      ),
    );
  }
}

/// Figures in equal columns, or one below the other when they are too narrow.
class FigureRow extends StatelessWidget {
  const FigureRow({required this.figures, super.key});

  final List<Figure> figures;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth / figures.length >= 96 * scale
            ? figures.length
            : 1;
        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, figure) in figures.indexed) ...[
                if (i > 0) const SizedBox(height: DarbSpace.xs),
                figure,
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, figure) in figures.indexed) ...[
                if (i > 0) const SizedBox(width: DarbSpace.xs),
                Expanded(child: figure),
              ],
            ],
          ),
        );
      },
    );
  }
}
