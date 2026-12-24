import 'package:material_ui/material_ui.dart';

import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';

String attendanceStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'PRESENT' => l10n.statusPresent,
    'LATE' => l10n.statusLate,
    'ABSENT' => l10n.statusAbsent,
    'EXCUSED' => l10n.statusExcused,
    'HOLIDAY' => l10n.statusHoliday,
    _ => status,
  };
}

String absenceReasonLabel(AppLocalizations l10n, String reason) {
  return switch (reason) {
    'SICK' => l10n.reasonSick,
    'FAMILY' => l10n.reasonFamily,
    'TRAVEL' => l10n.reasonTravel,
    'PERSONAL' => l10n.reasonPersonal,
    'OTHER' => l10n.reasonOther,
    _ => reason,
  };
}

IconData attendanceStatusIcon(String status) {
  return switch (status) {
    'PRESENT' => Icons.check_circle_outline,
    'LATE' => Icons.schedule,
    'ABSENT' => Icons.cancel_outlined,
    'EXCUSED' => Icons.info_outline,
    'HOLIDAY' => Icons.event_outlined,
    _ => Icons.circle_outlined,
  };
}

StatusTone attendanceStatusTone(String status) => toneForStatus(status);

/// Enrollment labels are stored as "student · circle". The roster already
/// shows the circle, so only the student name is returned.
String rosterStudentName(LookupOption enrollment) {
  final label = enrollment.label.trim();
  final split = label.indexOf(' · ');
  if (split <= 0) return label;
  return label.substring(0, split).trim();
}
