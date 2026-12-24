import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';

/// One-tap status marks for a single roster row.
///
/// Five equal 44pt targets stay on one line at 320pt. The selected mark is
/// toned; its word is announced with the student name.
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
    return Row(
      children: [
        for (var i = 0; i < AttendanceStatus.values.length; i++) ...[
          if (i > 0) const SizedBox(width: DarbSpace.xxs),
          Expanded(
            child: _StatusMark(
              key: ValueKey(
                'roster-status-$enrollmentId-${AttendanceStatus.values[i]}',
              ),
              studentName: studentName,
              status: AttendanceStatus.values[i],
              label: attendanceStatusLabel(l10n, AttendanceStatus.values[i]),
              selected: AttendanceStatus.values[i] == selected,
              onTap: () => onChanged(AttendanceStatus.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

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
      child: Tooltip(
        message: label,
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(DarbRadius.control),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DarbRadius.control),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Center(
                child: Icon(attendanceStatusIcon(status), size: 22, color: ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
