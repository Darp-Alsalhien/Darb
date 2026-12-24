import '../../../l10n/app_localizations.dart';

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
