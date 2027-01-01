import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../l10n/app_localizations.dart';
import '../quran/surahs.dart';

String? _statusLabelOrNull(AppLocalizations l10n, String value) {
  return switch (value) {
    'PRESENT' => l10n.statusPresent,
    'LATE' => l10n.statusLate,
    'ABSENT' => l10n.statusAbsent,
    'EXCUSED' => l10n.statusExcused,
    'HOLIDAY' => l10n.statusHoliday,
    'ACTIVE' => l10n.statusActive,
    'PENDING' => l10n.statusPending,
    'REJECTED' => l10n.statusRejected,
    'APPROVED' => l10n.statusApproved,
    'COMPLETED' => l10n.statusCompleted,
    'IN_PROGRESS' => l10n.statusInProgress,
    'PLANNING' => l10n.statusPlanning,
    'PAUSED' => l10n.statusPaused,
    'ENDED' => l10n.statusEnded,
    'ARCHIVED' => l10n.statusArchived,
    'CANCELLED' => l10n.statusCancelled,
    'PAID' => l10n.statusPaid,
    'PARTIAL' => l10n.statusPartial,
    'OVERDUE' => l10n.statusOverdue,
    'WAIVED' => l10n.statusWaived,
    'REFUNDED' => l10n.statusRefunded,
    'SENT' => l10n.statusSent,
    'READ' => l10n.statusRead,
    'DELIVERED' => l10n.statusDelivered,
    'FAILED' => l10n.statusFailed,
    'WITHDRAWN' => l10n.statusWithdrawn,
    _ => null,
  };
}

/// Localizes a picker option's subtitle: when the subtitle is the raw status
/// it goes through [statusLabel], otherwise free text stays unchanged.
String? optionSubtitleLabel(AppLocalizations l10n, LookupOption option) {
  final subtitle = option.subtitle;
  if (subtitle == null || subtitle.isEmpty) return null;
  if (option.extra['status'] == subtitle) return statusLabel(l10n, subtitle);
  return enumLabel(l10n, subtitle);
}

/// Localizes a value known to be a status, or "Unknown status" if unrecognized.
String statusLabel(AppLocalizations l10n, String raw) {
  final value = raw.trim().toUpperCase();
  return _statusLabelOrNull(l10n, value) ?? l10n.statusUnknown;
}

String enumLabel(AppLocalizations l10n, String value) {
  final status = _statusLabelOrNull(l10n, value);
  if (status != null) return status;
  return switch (value) {
    'SICK' => l10n.reasonSick,
    'FAMILY' => l10n.reasonFamily,
    'TRAVEL' => l10n.reasonTravel,
    'PERSONAL' => l10n.reasonPersonal,
    'OTHER' => l10n.reasonOther,
    'BEGINNER' => l10n.levelBeginner,
    'INTERMEDIATE' => l10n.levelIntermediate,
    'ADVANCED' => l10n.levelAdvanced,
    'MEMORIZATION' => l10n.levelMemorization,
    'IJAZAH' => l10n.levelIjazah,
    'IN_PERSON' => l10n.typeInPerson,
    'ONLINE' => l10n.typeOnline,
    'HYBRID' => l10n.typeHybrid,
    'EXCELLENT' => l10n.gradeExcellent,
    'VERY_GOOD' => l10n.gradeVeryGood,
    'GOOD' => l10n.gradeGood,
    'ACCEPTABLE' => l10n.gradeAcceptable,
    'AWAITING_TEACHER' => l10n.waitingForTeacher,
    'AWAITING_GRADE' => l10n.waitingForGrade,
    'FAIR' => l10n.gradeFair,
    'POOR' => l10n.gradePoor,
    'CASH' => l10n.methodCash,
    'BANK_TRANSFER' => l10n.methodBankTransfer,
    'CARD' => l10n.methodCard,
    'MONTHLY' => l10n.cycleMonthly,
    'QUARTERLY' => l10n.cycleQuarterly,
    'SEMESTER' => l10n.cycleSemester,
    'ANNUAL' => l10n.cycleAnnual,
    'ONE_TIME' => l10n.cycleOneTime,
    'FULL_ACCESS' => l10n.permissionFullAccess,
    'MANAGE_TEACHERS' => l10n.permissionManageTeachers,
    'MANAGE_STUDENTS' => l10n.permissionManageStudents,
    'MANAGE_CIRCLES' => l10n.permissionManageCircles,
    'MANAGE_PAYMENTS' => l10n.permissionManagePayments,
    'VIEW_REPORTS' => l10n.permissionViewReports,
    'ATTENDANCE_SUMMARY' => l10n.reportAttendanceSummary,
    'FINANCIAL' => l10n.reportFinancial,
    'STUDENT_PROGRESS' => l10n.reportStudentProgress,
    'TEACHER_PERFORMANCE' => l10n.reportTeacherPerformance,
    'ENROLLMENT' => l10n.reportEnrollment,
    'ATTENDANCE' => l10n.achievementAttendance,
    'RECITATION' => l10n.achievementRecitation,
    'COMPETITION' => l10n.achievementCompetition,
    'MILESTONE' => l10n.achievementMilestone,
    'IN_APP' => l10n.channelInApp,
    'EMAIL' => l10n.channelEmail,
    'SMS' => l10n.channelSms,
    'PUSH' => l10n.channelPush,
    _ => value,
  };
}

String paymentMethodLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'CASH' => l10n.methodCash,
    'BANK_TRANSFER' => l10n.methodBankTransfer,
    'CARD' => l10n.methodCard,
    'ONLINE' => l10n.methodOnline,
    'OTHER' => l10n.methodOther,
    _ => enumLabel(l10n, value),
  };
}

String achievementTypeLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'MEMORIZATION' => l10n.achievementMemorization,
    'ATTENDANCE' => l10n.achievementAttendance,
    'RECITATION' => l10n.achievementRecitation,
    'COMPETITION' => l10n.achievementCompetition,
    'MILESTONE' => l10n.achievementMilestone,
    _ => enumLabel(l10n, value),
  };
}

String localizeCatalogText(AppLocalizations l10n, String text) {
  if (text.contains(' · ')) {
    return text
        .split(' · ')
        .map((part) => localizeCatalogText(l10n, part.trim()))
        .join(' · ');
  }
  final surah = RegExp(r'^Surah\s+(\d+)(?:\s+·\s+(.+))?$').firstMatch(text);
  if (surah != null) {
    final number = surah.group(1)!;
    final grade = surah.group(2);
    final name = surahName(int.tryParse(number) ?? number, l10n.localeName);
    if (grade == null || grade.isEmpty) return l10n.surahTitle(name);
    return '${l10n.surahTitle(name)} · ${enumLabel(l10n, grade)}';
  }
  return enumLabel(l10n, text);
}

String fieldLabel(AppLocalizations l10n, String key) {
  final mapped = switch (key) {
    'fullName' => l10n.fieldFullName,
    'mosqueName' => l10n.fieldMosqueName,
    'studentName' => l10n.fieldStudent,
    'teacherName' => l10n.fieldTeacher,
    'circleName' => l10n.fieldCircleName,
    'sessionDate' => l10n.fieldSessionDate,
    'status' => l10n.fieldStatus,
    'scheduledStart' => l10n.fieldScheduledStartOptional,
    'absenceReason' => l10n.fieldAbsenceReason,
    'level' => l10n.fieldCircleLevel,
    'type' => l10n.fieldCircleType,
    'capacity' => l10n.fieldCapacityOptional,
    'startTime' => l10n.fieldStartTimeOptional,
    'endTime' => l10n.fieldEndTimeOptional,
    'permission' => l10n.fieldPermission,
    'relationship' => l10n.fieldRelationship,
    'amount' => l10n.fieldAmount,
    'dueDate' => l10n.fieldDueDate,
    'amountPaid' => l10n.fieldAmountPaid,
    'method' => l10n.fieldPaymentMethod,
    'cycle' => l10n.fieldPaymentCycle,
    'title' => l10n.fieldTitle,
    'parentInviteCode' => l10n.parentInviteCode,
    'role' => l10n.fieldRole,
    'email' => l10n.emailLabel,
    'city' => l10n.fieldCity,
    'filters' => l10n.fieldFilters,
    'nationalId' => l10n.fieldNationalIdOptional,
    'medicalNotes' => l10n.fieldMedicalNotesOptional,
    'memorizedJuz' => l10n.fieldMemorizedJuzOptional,
    'timezone' => l10n.fieldTimezoneOptional,
    'addressCountry' => l10n.fieldCountry,
    'addressState' => l10n.fieldState,
    'phone' => l10n.fieldPhoneOptional,
    'specialization' => l10n.fieldSpecializationOptional,
    'bio' => l10n.fieldBioOptional,
    'isAvailable' => l10n.fieldAvailable,
    'teacherNotes' => l10n.fieldTeacherNotesOptional,
    'description' => l10n.fieldDescriptionOptional,
    _ => null,
  };
  if (mapped != null) return mapped;
  final spaced = key.replaceAll('.', ' · ').replaceAllMapped(
        RegExp(r'([a-z0-9])([A-Z])'),
        (match) => '${match[1]} ${match[2]}',
      );
  if (spaced.isEmpty) return key;
  return spaced[0].toUpperCase() + spaced.substring(1);
}
