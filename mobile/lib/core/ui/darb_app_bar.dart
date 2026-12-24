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
          final painter = TextPainter(
            text: TextSpan(text: title, style: baseStyle),
            maxLines: 1,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.maybeLocaleOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          final fits = !painter.didExceedMaxLines;
          painter.dispose();
          if (fits) return Text(title);
          return Text(
            title,
            style: theme.textTheme.titleMedium ?? baseStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
          );
        },
      ),
    );
  }
}
