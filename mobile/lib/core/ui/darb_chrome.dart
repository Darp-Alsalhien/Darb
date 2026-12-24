import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_metrics.dart';

/// Pinned action area. Surface tone, safe-area aware, rides above the keyboard.
///
/// Usage: `DarbBottomBar(child: LanternSubmitButton(…))`
class DarbBottomBar extends StatelessWidget {
  const DarbBottomBar({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Material(
      color: tokens.surface,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              DarbSpace.pageGutter,
              DarbSpace.sm,
              DarbSpace.pageGutter,
              DarbSpace.sm,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Rounded modal sheet with a drag handle and title.
///
/// Usage: `showDarbSheet(context: context, title: l10n.sectionActions, builder: …)`
Future<T?> showDarbSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final tokens = AppThemeTokens.of(context);
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: isScrollControlled,
    backgroundColor: tokens.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(DarbRadius.sheet),
      ),
    ),
    builder: (sheetContext) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.92;
      return SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: DarbSpace.pageGutter,
            end: DarbSpace.pageGutter,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + DarbSpace.md,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: DarbSpace.md),
                Flexible(
                  fit: FlexFit.loose,
                  child: SingleChildScrollView(
                    child: builder(sheetContext),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Small staggered fade and rise. Disabled when animations are off.
///
/// Usage: `DarbEntrance(index: i, child: tile)`
class DarbEntrance extends StatelessWidget {
  const DarbEntrance({
    required this.child,
    this.index = 0,
    super.key,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = DarbMotion.of(context, DarbMotion.normal);
    if (duration == Duration.zero) return child;
    final delay = DarbMotion.of(
      context,
      Duration(milliseconds: 40 * index.clamp(0, 8)),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: Interval(
        delay.inMilliseconds / (duration + delay).inMilliseconds.clamp(1, 10000),
        1,
        curve: DarbMotion.curve,
      ),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
