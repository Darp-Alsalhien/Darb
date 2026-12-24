import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    final dismissible =
        ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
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
          final maxWidth =
              (constraints.maxWidth - endPadding).clamp(0.0, double.infinity);
          final direction = Directionality.of(context);
          final scaler = MediaQuery.textScalerOf(context);
          final locale = Localizations.maybeLocaleOf(context);

          bool fitsTitleMedium() {
            final painter = TextPainter(
              text: TextSpan(
                text: title,
                style: theme.textTheme.titleMedium ?? baseStyle,
              ),
              maxLines: 2,
              textDirection: direction,
              textScaler: scaler,
              locale: locale,
            )..layout(maxWidth: maxWidth);
            final fits = !painter.didExceedMaxLines;
            painter.dispose();
            return fits;
          }

          final painter = TextPainter(
            text: TextSpan(text: title, style: baseStyle),
            maxLines: 1,
            textDirection: direction,
            textScaler: scaler,
            locale: locale,
          )..layout(maxWidth: maxWidth);
          final fits = !painter.didExceedMaxLines;
          painter.dispose();

          final Widget child;
          if (fits) {
            child = Text(title);
          } else if (fitsTitleMedium()) {
            child = Text(
              title,
              style: theme.textTheme.titleMedium ?? baseStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            );
          } else {
            child = Text(
              title,
              style: theme.textTheme.titleSmall ?? baseStyle,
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
