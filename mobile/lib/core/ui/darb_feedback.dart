import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import 'darb_mark.dart';
import 'darb_metrics.dart';

/// Empty or error state. Scrolls instead of overflowing on short screens.
///
/// Usage: `DarbMessagePane(icon: Icons.inbox_outlined, title: l10n.emptyList)`
class DarbMessagePane extends StatelessWidget {
  const DarbMessagePane({
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: DarbSpace.lg,
            vertical: DarbSpace.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth.isFinite
                  ? (constraints.maxWidth - DarbSpace.lg * 2)
                      .clamp(0, double.infinity)
                  : 0,
              minHeight: constraints.maxHeight.isFinite
                  ? (constraints.maxHeight - DarbSpace.xl * 2)
                      .clamp(0, double.infinity)
                  : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Nuqta(size: 8, color: tokens.gold),
                const SizedBox(height: DarbSpace.sm),
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tokens.sunken,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: tokens.muted),
                ),
                const SizedBox(height: DarbSpace.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                if (body != null) ...[
                  const SizedBox(height: DarbSpace.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      body!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: tokens.muted),
                    ),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: DarbSpace.lg),
                  FilledButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Calm list placeholder. No shimmer when animations are disabled.
///
/// Usage: `DarbSkeletonList(rows: 6)`
class DarbSkeletonList extends StatefulWidget {
  const DarbSkeletonList({
    this.rows = 5,
    super.key,
  });

  final int rows;

  @override
  State<DarbSkeletonList> createState() => _DarbSkeletonListState();
}

class _DarbSkeletonListState extends State<DarbSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: DarbMotion.slow,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = reduce ? 0.7 : 0.55 + 0.25 * _controller.value;
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.rows,
          separatorBuilder: (_, _) => const SizedBox(height: DarbSpace.sm),
          itemBuilder: (context, index) {
            return Container(
              height: 56,
              decoration: BoxDecoration(
                color: tokens.sunken.withValues(alpha: t),
                borderRadius: BorderRadius.circular(DarbRadius.control),
              ),
            );
          },
        );
      },
    );
  }
}
