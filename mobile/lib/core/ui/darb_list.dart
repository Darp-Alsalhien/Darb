import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_avatar.dart';
import 'darb_metrics.dart';
import 'darb_status.dart';
import 'darb_text_metrics.dart';

/// Inset grouped surface with hairline dividers between [children].
///
/// Usage: `DarbGroup(title: l10n.sectionDetails, children: tiles)`
class DarbGroup extends StatelessWidget {
  const DarbGroup({
    required this.children,
    this.title,
    this.trailing,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final radius = BorderRadius.circular(
      tokens.radius >= DarbRadius.card ? DarbRadius.card : tokens.radius,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          DarbSectionHeader(
            title: title!,
            trailing: trailing,
            dense: true,
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: tokens.shadow.a == 0
                ? null
                : [
                    BoxShadow(
                      color: tokens.shadow,
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Material(
            color: tokens.surface,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1)
                    Divider(
                      height: 1,
                      indent: DarbSpace.md,
                      endIndent: DarbSpace.md,
                      color: tokens.surfaceBorder,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Title row for a group or list. Marked as a header for screen readers.
///
/// Usage: `DarbSectionHeader(title: l10n.sectionSchedule, caption: '…')`
class DarbSectionHeader extends StatelessWidget {
  const DarbSectionHeader({
    required this.title,
    this.caption,
    this.trailing,
    this.dense = false,
    super.key,
  });

  final String title;
  final String? caption;
  final Widget? trailing;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: dense ? DarbSpace.xs : DarbSpace.md,
          top: DarbSpace.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (caption != null) ...[
                    const SizedBox(height: DarbSpace.xxs),
                    Text(
                      caption!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: tokens.muted),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// One row in a [DarbGroup]. Text wraps; the whole row is one semantics node.
///
/// Usage: `DarbTile(title: name, subtitle: role, onTap: open, chevron: true)`
class DarbTile extends StatefulWidget {
  const DarbTile({
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.chevron = false,
    this.destructive = false,
    super.key,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final bool destructive;

  @override
  State<DarbTile> createState() => _DarbTileState();
}

class _DarbTileState extends State<DarbTile> {
  final _leadingKey = GlobalKey();
  double? _measuredLeadingWidth;

  double? _knownLeadingWidth(BuildContext context, Widget? leading) {
    if (leading == null) return 0;
    if (leading is DarbIconBadge) return DarbIconBadge.size;
    if (leading is DarbAvatar) return leading.size;
    if (leading is Icon) {
      return leading.size ?? IconTheme.of(context).size ?? 24;
    }
    if (leading is SizedBox) return leading.width;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final titleColor = widget.destructive ? tokens.danger : tokens.ink;
    final titleStyle = theme.textTheme.titleSmall?.copyWith(color: titleColor);
    final leading = widget.leading;
    final trailing = widget.trailing;
    final knownLeadingWidth = _knownLeadingWidth(context, leading);
    if (leading != null && knownLeadingWidth == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final renderObject = _leadingKey.currentContext?.findRenderObject();
        if (renderObject is! RenderBox || !renderObject.hasSize) return;
        final width = renderObject.size.width;
        if (width != _measuredLeadingWidth) {
          setState(() => _measuredLeadingWidth = width);
        }
      });
    }
    final leadingWidth = knownLeadingWidth ?? _measuredLeadingWidth ?? 0;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.md,
          DarbSpace.sm,
          DarbSpace.md,
          DarbSpace.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final rowWidth = constraints.maxWidth;
            final trailingCap = rowWidth * 0.45;
            final direction = Directionality.of(context);
            final scaler = MediaQuery.textScalerOf(context);
            final locale = Localizations.maybeLocaleOf(context);
            final wordWidth = darbLongestWordWidth(
              text: widget.title,
              style: titleStyle ?? const TextStyle(),
              direction: direction,
              textScaler: scaler,
              locale: locale,
            );
            final leadingSpace = leading == null
                ? 0.0
                : leadingWidth + DarbSpace.sm;
            final trailingSpace = trailing == null
                ? 0.0
                : DarbSpace.xs + trailingCap;
            const chevronWidth = 22.0;
            final roomWithChevron =
                rowWidth -
                leadingSpace -
                trailingSpace -
                (widget.chevron ? chevronWidth : 0);
            final roomWithoutChevron = rowWidth - leadingSpace - trailingSpace;
            final showChevron = widget.chevron && wordWidth <= roomWithChevron;
            final leadingAbove =
                !showChevron &&
                leading != null &&
                wordWidth > roomWithoutChevron;
            final text = MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.title, style: titleStyle),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.muted,
                      ),
                    ),
                  ],
                ],
              ),
            );
            final trailingChild = trailing == null
                ? null
                : ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: trailingCap),
                    child: trailing,
                  );
            if (leadingAbove) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeyedSubtree(key: _leadingKey, child: leading),
                  const SizedBox(height: DarbSpace.xs),
                  Row(
                    children: [
                      Expanded(child: text),
                      if (trailingChild != null) ...[
                        const SizedBox(width: DarbSpace.xs),
                        trailingChild,
                      ],
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                if (leading != null) ...[
                  KeyedSubtree(key: _leadingKey, child: leading),
                  const SizedBox(width: DarbSpace.sm),
                ],
                Expanded(child: text),
                if (trailingChild != null) ...[
                  const SizedBox(width: DarbSpace.xs),
                  trailingChild,
                ],
                if (showChevron)
                  ExcludeSemantics(
                    child: Icon(
                      Icons.chevron_right,
                      color: tokens.muted,
                      size: 22,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );

    if (widget.onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: widget.onTap, child: row),
    );
  }
}

/// Standard leading badge for a [DarbTile].
///
/// Usage: `DarbIconBadge(icon: Icons.menu_book_outlined, tone: StatusTone.info)`
class DarbIconBadge extends StatelessWidget {
  const DarbIconBadge({
    required this.icon,
    this.tone,
    super.key,
  });

  static const double size = 36;

  final IconData icon;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final colors = toneColors(tokens, tone ?? StatusTone.neutral);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        child: Icon(icon, size: 20, color: colors.foreground),
      ),
    );
  }
}
