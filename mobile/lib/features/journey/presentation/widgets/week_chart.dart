import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/journey.dart';
import '../journey_labels.dart';

/// Points per week, oldest first. Each column is read out with its date.
class WeekChart extends StatelessWidget {
  const WeekChart({required this.history, super.key});

  final List<WeekPoints> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    if (history.isEmpty) return const SizedBox.shrink();
    var max = 0;
    for (final week in history) {
      if (week.points > max) max = week.points;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final week in history)
              Expanded(
                child: Semantics(
                  label: l10n.journeyWeekSemantics(
                    shortDate(context, week.weekStart),
                    week.points,
                  ),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('${week.points}', style: text.bodySmall),
                      ),
                      SizedBox(
                        height: 96,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: WeekBarPainter(
                            fraction: max == 0 ? 0 : week.points / max,
                            color: tokens.gold,
                            base: tokens.sunken,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: DarbSpace.xxs),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final week in [history.first, history.last])
                Flexible(
                  child: Text(
                    shortDate(context, week.weekStart),
                    style: text.bodySmall?.copyWith(color: tokens.muted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class WeekBarPainter extends CustomPainter {
  const WeekBarPainter({
    required this.fraction,
    required this.color,
    required this.base,
  });

  final double fraction;
  final Color color;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * 0.6;
    final left = (size.width - width) / 2;
    RRect bar(double height) => RRect.fromRectAndRadius(
      Rect.fromLTWH(left, size.height - height, width, height),
      const Radius.circular(6),
    );
    canvas.drawRRect(bar(size.height), Paint()..color = base);
    if (fraction > 0) {
      final height = (size.height * fraction).clamp(6.0, size.height);
      canvas.drawRRect(bar(height), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(WeekBarPainter old) =>
      old.fraction != fraction || old.color != color || old.base != base;
}
