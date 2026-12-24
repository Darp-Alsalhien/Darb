import 'package:material_ui/material_ui.dart';

import 'darb_text_metrics.dart';

/// App bar with a 60px toolbar whose title drops to two lines when one is tight.
///
/// Usage: `DarbAppBar(title: l10n.pageTitle, actions: const [IconButton(...)])`
class DarbAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DarbAppBar({
    required this.title,
    this.actions,
    this.backgroundColor,
    super.key,
  });

  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  bool _titleFits({
    required String text,
    required TextStyle style,
    required int maxLines,
    required double maxWidth,
    required TextDirection direction,
    required TextScaler scaler,
    required Locale? locale,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
    )..layout(maxWidth: maxWidth);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    if (!fits) return false;
    if (maxLines == 1) return true;
    return darbLongestWordWidth(
          text: text,
          style: style,
          direction: direction,
          textScaler: scaler,
          locale: locale,
        ) <=
        maxWidth;
  }

  @override
  Widget build(BuildContext context) {
    final dismissible = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return AppBar(
      toolbarHeight: 60,
      titleSpacing: dismissible ? 0 : 20,
      backgroundColor: backgroundColor,
      actions: actions,
      title: LayoutBuilder(
        builder: (context, constraints) {
          final theme = Theme.of(context);
          final baseStyle = theme.textTheme.titleLarge ?? const TextStyle();
          final padEnd = dismissible && (actions == null || actions!.isEmpty);
          final endPadding = padEnd ? 16.0 : 0.0;
          final maxWidth = (constraints.maxWidth - endPadding).clamp(
            0.0,
            double.infinity,
          );
          final direction = Directionality.of(context);
          final scaler = MediaQuery.textScalerOf(context);
          final locale = Localizations.maybeLocaleOf(context);

          final fitsTitleLarge = _titleFits(
            text: title,
            style: baseStyle,
            maxLines: 1,
            maxWidth: maxWidth,
            direction: direction,
            scaler: scaler,
            locale: locale,
          );
          final mediumStyle = theme.textTheme.titleMedium ?? baseStyle;
          final fitsTitleMedium =
              !fitsTitleLarge &&
              _titleFits(
                text: title,
                style: mediumStyle,
                maxLines: 2,
                maxWidth: maxWidth,
                direction: direction,
                scaler: scaler,
                locale: locale,
              );

          final Widget child;
          if (fitsTitleLarge) {
            child = Text(title);
          } else if (fitsTitleMedium) {
            child = Text(
              title,
              style: mediumStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            );
          } else {
            final smallStyle = theme.textTheme.titleSmall ?? baseStyle;
            final wordWidth = darbLongestWordWidth(
              text: title,
              style: smallStyle,
              direction: direction,
              textScaler: scaler,
              locale: locale,
            );
            final fittedStyle = wordWidth > maxWidth && maxWidth > 0
                ? smallStyle.copyWith(
                    fontSize:
                        (smallStyle.fontSize ?? baseStyle.fontSize ?? 14) *
                        maxWidth /
                        wordWidth,
                  )
                : smallStyle;
            child = Text(
              title,
              style: fittedStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            );
          }
          if (endPadding == 0) return child;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: child,
          );
        },
      ),
    );
  }
}
