import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';
import 'darb_status.dart';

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
class DarbTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final titleColor = destructive ? tokens.danger : tokens.ink;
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
            final trailingCap = constraints.maxWidth * 0.45;
            return Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: DarbSpace.sm),
                ],
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: titleColor),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: tokens.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: DarbSpace.xs),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: trailingCap),
                    child: trailing!,
                  ),
                ],
                if (chevron)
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

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: row,
      ),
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

  final IconData icon;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final colors = toneColors(tokens, tone ?? StatusTone.neutral);
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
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
