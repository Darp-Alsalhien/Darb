import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';

/// One-tap status marks for a single roster row.
///
/// Every mark shows its word under the icon. The five stay on one line while
/// the longest word fits; otherwise they wrap into rows. The selected mark has
/// a border and a heavier word, so it does not rest on colour alone.
class RosterStatusBar extends StatelessWidget {
  const RosterStatusBar({
    required this.enrollmentId,
    required this.studentName,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final String enrollmentId;
  final String studentName;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const statuses = AttendanceStatus.values;
    final labels = [
      for (final status in statuses) attendanceStatusLabel(l10n, status),
    ];
    final style = _markStyle(context).copyWith(fontWeight: FontWeight.w700);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    var widest = 48.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final needed = painter.width + 2 * (_markBorder + _markInset) + 1;
      if (needed > widest) widest = needed;
      painter.dispose();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = DarbSpace.xxs;
        final fit = ((constraints.maxWidth + gap) / (widest + gap)).floor();
        // Five in one row, else three and two, else pairs, else one each.
        final columns = fit >= 5 ? 5 : fit.clamp(1, 3);
        return Column(
          children: [
            for (var start = 0; start < statuses.length; start += columns) ...[
              if (start > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var i = start;
                      i < start + columns && i < statuses.length;
                      i++
                    ) ...[
                      if (i > start) const SizedBox(width: gap),
                      Expanded(
                        child: _StatusMark(
                          key: ValueKey(
                            'roster-status-$enrollmentId-${statuses[i]}',
                          ),
                          studentName: studentName,
                          status: statuses[i],
                          label: labels[i],
                          selected: statuses[i] == selected,
                          onTap: () => onChanged(statuses[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

const _markBorder = 2.0;
const _markInset = 0.0;

TextStyle _markStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelSmall ?? const TextStyle(fontSize: 12);

class _StatusMark extends StatelessWidget {
  const _StatusMark({
    required this.studentName,
    required this.status,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String studentName;
  final String status;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = toneColors(tokens, attendanceStatusTone(status));
    final fill = selected ? colors.background : tokens.sunken;
    final ink = selected ? colors.foreground : tokens.muted;
    final semantics = l10n.rosterStatusSemantics(studentName, label);

    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DarbRadius.control),
          side: BorderSide(
            color: selected ? colors.foreground : Colors.transparent,
            width: _markBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DarbRadius.control),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _markInset + _markBorder,
                vertical: DarbSpace.xxs,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(attendanceStatusIcon(status), size: 22, color: ink),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: _markStyle(context).copyWith(
                      color: ink,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
