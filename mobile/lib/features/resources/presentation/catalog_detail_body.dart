import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/catalog_detail_fields.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/catalog_item.dart';
import 'catalog_list_row.dart';

class CatalogDetailIdentity extends StatelessWidget {
  const CatalogDetailIdentity({
    required this.destination,
    required this.item,
    super.key,
  });

  final AppDestination destination;
  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final identity = catalogIdentity(context, l10n, destination, item);
    final juz = destination == AppDestination.students
        ? int.tryParse(item.fields['memorizedJuz'] ?? '')
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _identityLeading(destination, identity.title),
            const SizedBox(width: DarbSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (identity.amount != null) ...[
                    Text(
                      identity.amount!,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: DarbSpace.xxs),
                    Semantics(
                      header: true,
                      child: Text(
                        identity.title,
                        textAlign: TextAlign.start,
                        textDirection: Directionality.of(context),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ] else
                    Semantics(
                      header: true,
                      child: Text(
                        identity.title,
                        textAlign: TextAlign.start,
                        textDirection: Directionality.of(context),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  if (identity.passage != null) ...[
                    const SizedBox(height: DarbSpace.xs),
                    Text(
                      identity.passage!,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                  if (identity.subtitle != null) ...[
                    const SizedBox(height: DarbSpace.xxs),
                    Text(
                      identity.subtitle!,
                      maxLines: identity.subtitle!.contains('@') ? 1 : 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign:
                          identity.subtitle!.contains('@') &&
                              Directionality.of(context) == TextDirection.rtl
                          ? TextAlign.right
                          : TextAlign.start,
                      textDirection: identity.subtitle!.contains('@')
                          ? TextDirection.ltr
                          : Directionality.of(context),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.muted,
                      ),
                    ),
                  ],
                  if (identity.pillRaw != null &&
                      identity.pillRaw!.isNotEmpty) ...[
                    const SizedBox(height: DarbSpace.sm),
                    StatusPill(
                      label: destination == AppDestination.achievements
                          ? achievementTypeLabel(l10n, identity.pillRaw!)
                          : enumLabel(l10n, identity.pillRaw!),
                      tone: toneForStatus(identity.pillRaw!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (juz != null) ...[
          const SizedBox(height: DarbSpace.lg),
          DarbCard(
            tone: DarbCardTone.sunken,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.juzPathLabel(juz.clamp(0, 30)),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: DarbSpace.xs),
                NuqtaPath(
                  total: 30,
                  filled: juz.clamp(0, 30),
                  semanticsLabel: l10n.juzPathLabel(juz.clamp(0, 30)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CatalogIdentity {
  const CatalogIdentity({
    required this.title,
    this.subtitle,
    this.passage,
    this.amount,
    this.pillRaw,
    this.shownValues = const {},
    this.shownKeys = const {},
  });

  final String title;
  final String? subtitle;
  final String? passage;
  final String? amount;
  final String? pillRaw;
  final Set<String> shownValues;
  final Set<String> shownKeys;
}

CatalogIdentity catalogIdentity(
  BuildContext context,
  AppLocalizations l10n,
  AppDestination destination,
  CatalogItem item,
) {
  final status = item.fields['status'] ?? item.fields['membershipStatus'];
  final grade = item.fields['grade'];
  final pillRaw = (status != null && status.isNotEmpty)
      ? status
      : (destination == AppDestination.progress ? grade : null);

  if (destination == AppDestination.payments) {
    final amount = item.fields['amount'] ?? item.fields['amountPaid'];
    final title =
        item.fields['studentName'] ?? localizeCatalogText(l10n, item.title);
    final due = formatCatalogField(context, 'dueDate', item.fields['dueDate']);
    return CatalogIdentity(
      title: title,
      amount: amount,
      subtitle: due,
      pillRaw: pillRaw,
      shownKeys: {
        if (amount != null) 'amount',
        'studentName',
        if (due != null) 'dueDate',
        if (pillRaw != null) 'status',
      },
      shownValues: {
        title,
        ?amount,
        ?due,
        ?pillRaw,
        if (pillRaw != null) enumLabel(l10n, pillRaw),
      },
    );
  }

  if (destination == AppDestination.progress) {
    final surah = item.fields['surahNumber'];
    final title = surah == null || surah.isEmpty
        ? localizeCatalogText(l10n, item.title)
        : l10n.surahTitle(surah);
    final passage = formatAyahRange(l10n, item);
    final student = item.fields['studentName'];
    return CatalogIdentity(
      title: title,
      passage: passage,
      subtitle: student,
      pillRaw: pillRaw,
      shownKeys: {
        'surahNumber',
        'ayahFrom',
        'ayahTo',
        if (student != null) 'studentName',
        if (pillRaw != null) 'grade',
      },
      shownValues: {
        title,
        ?surah,
        ?passage,
        ?student,
        ?pillRaw,
        if (pillRaw != null) enumLabel(l10n, pillRaw),
      },
    );
  }

  if (destination == AppDestination.achievements) {
    final title =
        item.fields['title'] ??
        (item.fields['type'] == null
            ? localizeCatalogText(l10n, item.title)
            : achievementTypeLabel(l10n, item.fields['type']!));
    final student = item.fields['studentName'];
    final type = item.fields['type'] ?? item.fields['achievementType'];
    return CatalogIdentity(
      title: title,
      subtitle: student,
      pillRaw: type,
      shownKeys: {
        'title',
        if (student != null) 'studentName',
        if (type != null) 'type',
        if (type != null) 'achievementType',
      },
      shownValues: {
        title,
        ?student,
        ?type,
        if (type != null) achievementTypeLabel(l10n, type),
      },
    );
  }

  final title = localizeCatalogText(l10n, item.title);
  final subtitle = _identitySubtitle(
    context,
    l10n,
    item,
    hide: pillRaw,
  );
  return CatalogIdentity(
    title: title,
    subtitle: subtitle,
    pillRaw: pillRaw,
    shownKeys: {
      if (pillRaw != null) 'status',
      if (pillRaw != null) 'membershipStatus',
      'fullName',
      'name',
      'studentName',
      'userName',
      'userFullName',
      'title',
    },
    shownValues: {
      title,
      ?subtitle,
      ?pillRaw,
      if (pillRaw != null) enumLabel(l10n, pillRaw),
      ...?subtitle
          ?.split(RegExp(r' · |\n'))
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty),
    },
  );
}

class CatalogFactGroup extends StatelessWidget {
  const CatalogFactGroup({
    required this.destination,
    required this.item,
    required this.valueOf,
    super.key,
  });

  final AppDestination destination;
  final CatalogItem item;
  final String Function(BuildContext context, AppLocalizations l10n, String key, String value)
  valueOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final identity = catalogIdentity(context, l10n, destination, item);
    final stackFacts =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.15;
    final rows = item.fields.entries.where((entry) {
      if (hideCatalogDetailField(entry.key, entry.value)) return false;
      if (identity.shownKeys.contains(entry.key)) return false;
      final formatted = valueOf(context, l10n, entry.key, entry.value);
      if (identity.shownValues.contains(entry.value) ||
          identity.shownValues.contains(formatted)) {
        return false;
      }
      if (destination == AppDestination.students &&
          entry.key == 'memorizedJuz') {
        return false;
      }
      return true;
    }).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    return DarbGroup(
      title: l10n.sectionDetails,
      children: [
        for (final entry in rows)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              DarbSpace.md,
              DarbSpace.sm,
              DarbSpace.md,
              DarbSpace.sm,
            ),
            child: stackFacts
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        catalogFieldLabel(l10n, entry.key),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: 2),
                      _FactValue(
                        fieldKey: entry.key,
                        value: valueOf(context, l10n, entry.key, entry.value),
                        alignEnd: false,
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          catalogFieldLabel(l10n, entry.key),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: tokens.muted),
                        ),
                      ),
                      const SizedBox(width: DarbSpace.sm),
                      Expanded(
                        flex: 3,
                        child: _FactValue(
                          fieldKey: entry.key,
                          value: valueOf(context, l10n, entry.key, entry.value),
                        ),
                      ),
                    ],
                  ),
          ),
      ],
    );
  }
}

String catalogFieldLabel(AppLocalizations l10n, String key) {
  final mapped = switch (key) {
    'fullName' || 'name' => l10n.fieldName,
    'mosqueName' => l10n.fieldMosqueName,
    'studentName' => l10n.fieldStudent,
    'teacherName' => l10n.fieldTeacher,
    'circleName' => l10n.fieldCircleName,
    'sessionDate' => l10n.fieldSessionDate,
    'status' || 'membershipStatus' => l10n.fieldStatus,
    'scheduledStart' => l10n.fieldScheduledStart,
    'actualCheckIn' => l10n.fieldActualCheckIn,
    'minutesLate' => l10n.fieldMinutesLate,
    'absenceReason' => l10n.fieldAbsenceReason,
    'level' => l10n.fieldCircleLevel,
    'type' => l10n.fieldCircleType,
    'capacity' => l10n.fieldCapacity,
    'startTime' => l10n.fieldStartTime,
    'endTime' => l10n.fieldEndTime,
    'daysOfWeek' => l10n.fieldDaysOfWeek,
    'roomOrLink' => l10n.fieldRoomOrLink,
    'permission' => l10n.fieldPermission,
    'relationship' => l10n.fieldRelationship,
    'amount' => l10n.fieldAmount,
    'dueDate' => l10n.fieldDueDate,
    'amountPaid' => l10n.fieldAmountPaid,
    'method' || 'paymentMethod' => l10n.fieldPaymentMethod,
    'cycle' => l10n.fieldPaymentCycle,
    'title' => l10n.fieldTitle,
    'parentInviteCode' => l10n.parentInviteCode,
    'role' => l10n.fieldRole,
    'email' => l10n.emailLabel,
    'city' => l10n.fieldCity,
    'filters' => l10n.fieldFilters,
    'nationalId' => l10n.fieldNationalId,
    'medicalNotes' => l10n.fieldMedicalNotes,
    'memorizedJuz' => l10n.fieldMemorizedJuz,
    'timezone' => l10n.fieldTimezone,
    'addressCountry' || 'country' => l10n.fieldCountry,
    'addressState' => l10n.fieldState,
    'phone' => l10n.fieldPhone,
    'specialization' => l10n.fieldSpecialization,
    'bio' => l10n.fieldBio,
    'isAvailable' || 'available' => l10n.fieldAvailable,
    'teacherNotes' => l10n.fieldTeacherNotes,
    'description' => l10n.fieldDescription,
    'notes' => l10n.fieldNotes,
    'surahNumber' => l10n.fieldSurahNumber,
    'ayahFrom' => l10n.fieldAyahFrom,
    'ayahTo' => l10n.fieldAyahTo,
    'grade' => l10n.fieldGrade,
    'tajweedScore' => l10n.fieldTajweedScore,
    'gender' => l10n.fieldGender,
    'dateOfBirth' => l10n.fieldDateOfBirth,
    'channel' => l10n.fieldChannel,
    'content' => l10n.fieldContent,
    'createdAt' => l10n.fieldCreatedAt,
    'userName' => l10n.fieldUserName,
    'userFullName' => l10n.fieldFullName,
    'parentName' => l10n.fieldParentName,
    'body' => l10n.fieldBody,
    'senderName' => l10n.fieldSenderName,
    'receiverName' => l10n.fieldReceiverName,
    'active' || 'isActive' => l10n.fieldActive,
    'primary' || 'isPrimary' => l10n.fieldPrimary,
    'audioUrl' => l10n.fieldAudioUrl,
    'mosque' => l10n.fieldMosque,
    'circle' => l10n.fieldCircle,
    'lastLogin' => l10n.fieldLastLogin,
    'yearsExperience' => l10n.fieldYearsExperience,
    'ijazahChain' => l10n.fieldIjazahChain,
    'joinedAt' => l10n.fieldJoinedAt,
    'totalAbsences' => l10n.fieldTotalAbsences,
    'totalLateArrivals' => l10n.fieldTotalLateArrivals,
    'enrolledAt' => l10n.fieldEnrolledAt,
    'discount' => l10n.fieldDiscount,
    'paidDate' => l10n.fieldPaidDate,
    'receiptUrl' => l10n.fieldReceiptUrl,
    'generatedAt' => l10n.fieldGeneratedAt,
    'fileUrl' => l10n.fieldFileUrl,
    'receivesNotifications' => l10n.fieldReceivesNotifications,
    'sentAt' => l10n.fieldSentAt,
    'deliveredAt' => l10n.fieldDeliveredAt,
    'metadata' => l10n.fieldMetadata,
    'isPrimaryAdmin' => l10n.fieldPrimaryAdmin,
    'assignedAt' => l10n.fieldAssignedAt,
    'addressPostalCode' => l10n.fieldPostalCode,
    'addressStreet' => l10n.fieldStreet,
    'addressHouseNumber' => l10n.fieldHouseNumber,
    'logoUrl' => l10n.fieldLogoUrl,
    'settings' => l10n.fieldSettings,
    'requestedRole' => l10n.fieldRole,
    'reviewedAt' => l10n.fieldReviewedAt,
    'lateThresholdMinutes' => l10n.fieldLateThreshold,
    'monthlyFee' => l10n.fieldMonthlyFee,
    'parentNotified' => l10n.fieldParentNotified,
    'excuseDocumentUrl' => l10n.fieldExcuseDocumentUrl,
    'badgeUrl' => l10n.fieldBadgeUrl,
    'awardedDate' => l10n.fieldAwardedDate,
    'completedDate' => l10n.fieldCompletedDate,
    'enrolledDate' => l10n.fieldEnrolledDate,
    'withdrawnDate' => l10n.fieldWithdrawnDate,
    'targetSurah' => l10n.fieldTargetSurahDetail,
    'targetJuz' => l10n.fieldTargetJuzDetail,
    'avatarUrl' => l10n.fieldAvatarUrl,
    'userEmail' => l10n.emailLabel,
    'subject' => l10n.fieldTitle,
    'summary' => l10n.fieldSummary,
    'kind' => l10n.fieldKind,
    'readAt' => l10n.fieldReadAt,
    'densityScore' => l10n.fieldDensityScore,
    'inviteCode' => l10n.joinMosqueInviteCode,
    'adminInviteCode' => l10n.inviteCodeAdmin,
    'teacherInviteCode' => l10n.inviteCodeTeacher,
    'studentInviteCode' => l10n.inviteCodeStudent,
    'recordedBy' => l10n.fieldRecordedBy,
    'awardedBy' => l10n.fieldAwardedBy,
    'assignedBy' => l10n.fieldAssignedBy,
    'approvedBy' => l10n.fieldApprovedBy,
    'generatedBy' => l10n.fieldGeneratedBy,
    'setBy' => l10n.fieldSetBy,
    _ => null,
  };
  if (mapped != null) return mapped;
  if (key.contains('.')) {
    return catalogFieldLabel(l10n, key.split('.').last);
  }
  final fallback = fieldLabel(l10n, key);
  return fallback.replaceAll(
    RegExp(r'\s*\((optional|Optional|اختياري)\)\s*$'),
    '',
  );
}

String catalogFieldValue(
  BuildContext context,
  AppLocalizations l10n,
  String key,
  String value,
) {
  final formatted = formatCatalogField(context, key, value);
  if (formatted != null && formatted != value) return formatted;
  if (key == 'method' || key == 'paymentMethod') {
    return paymentMethodLabel(l10n, value);
  }
  if (key == 'type' || key == 'achievementType') {
    return achievementTypeLabel(l10n, value);
  }
  if (key == 'daysOfWeek') return formatDaysOfWeek(l10n, value);
  if (key == 'gender') {
    return switch (value.toUpperCase()) {
      'MALE' => l10n.genderMale,
      'FEMALE' => l10n.genderFemale,
      _ => enumLabel(l10n, value),
    };
  }
  if (key == 'relationship') {
    return switch (value.toUpperCase()) {
      'FATHER' => l10n.relationshipFather,
      'MOTHER' => l10n.relationshipMother,
      'GUARDIAN' => l10n.relationshipGuardian,
      'OTHER' => l10n.relationshipOther,
      _ => enumLabel(l10n, value),
    };
  }
  if (key == 'role' || key == 'requestedRole') {
    return switch (value.toUpperCase()) {
      'MOSQUE_ADMIN' => l10n.roleMosqueAdmin,
      'SUPER_ADMIN' => l10n.roleSuperAdmin,
      _ => enumLabel(l10n, value),
    };
  }
  final lower = value.toLowerCase();
  if (lower == 'true') return l10n.valueYes;
  if (lower == 'false') return l10n.valueNo;
  return enumLabel(l10n, value);
}

class CatalogActionTile {
  const CatalogActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class CatalogPrimaryBar extends StatelessWidget {
  const CatalogPrimaryBar({
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final secondary = secondaryLabel;
    final primary = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.lantern,
        foregroundColor: tokens.onLantern,
        minimumSize: const Size.fromHeight(52),
      ),
      onPressed: onPrimary,
      child: Text(primaryLabel, textAlign: TextAlign.center),
    );
    if (secondary == null || onSecondary == null) return primary;
    final reject = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.danger,
        side: BorderSide(color: tokens.danger),
        minimumSize: const Size.fromHeight(52),
      ),
      onPressed: onSecondary,
      child: Text(secondary, textAlign: TextAlign.center),
    );
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final stack = MediaQuery.sizeOf(context).width < 360 || scale > 1.15;
    if (stack) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          reject,
          const SizedBox(height: DarbSpace.sm),
          primary,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: reject),
        const SizedBox(width: DarbSpace.sm),
        Expanded(child: primary),
      ],
    );
  }
}

class _FactValue extends StatelessWidget {
  const _FactValue({
    required this.fieldKey,
    required this.value,
    this.alignEnd = true,
  });

  final String fieldKey;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final ltr = _keepLtr(fieldKey);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      value,
      textAlign: alignEnd
          ? TextAlign.end
          : (ltr && rtl ? TextAlign.right : TextAlign.start),
      textDirection: ltr ? TextDirection.ltr : null,
      maxLines: ltr ? 1 : 4,
      overflow: ltr ? TextOverflow.ellipsis : TextOverflow.fade,
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

bool _keepLtr(String key) {
  final lower = key.toLowerCase();
  return lower.contains('email') ||
      lower.contains('phone') ||
      lower.contains('code') ||
      lower.contains('timezone') ||
      lower.contains('ayah') ||
      lower.contains('time') ||
      lower.contains('start') ||
      lower.contains('checkin') ||
      lower == 'nationalid' ||
      lower.contains('url');
}

Widget _identityLeading(AppDestination destination, String title) {
  switch (destination) {
    case AppDestination.students:
    case AppDestination.teachers:
    case AppDestination.mosqueAdmins:
    case AppDestination.parentStudents:
    case AppDestination.enrollments:
    case AppDestination.attendance:
    case AppDestination.payments:
    case AppDestination.messages:
      return DarbAvatar(name: title, size: 56);
    case AppDestination.circles:
      return const _IdentityBadge(icon: Icons.groups_outlined);
    case AppDestination.progress:
      return const _IdentityBadge(icon: Icons.menu_book_outlined);
    case AppDestination.achievements:
      return const _IdentityBadge(icon: Icons.workspace_premium_outlined);
    case AppDestination.notifications:
      return const _IdentityBadge(icon: Icons.notifications_outlined);
    case AppDestination.mosques:
      return const _IdentityBadge(icon: Icons.account_balance_outlined);
    case AppDestination.reports:
      return const _IdentityBadge(icon: Icons.assessment_outlined);
    case AppDestination.admin:
    case AppDestination.profile:
    case AppDestination.home:
      return const _IdentityBadge(icon: Icons.article_outlined);
  }
}

class _IdentityBadge extends StatelessWidget {
  const _IdentityBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tokens.sunken,
          borderRadius: BorderRadius.circular(DarbRadius.control),
        ),
        child: Icon(icon, size: 28, color: tokens.lantern),
      ),
    );
  }
}

String? _identitySubtitle(
  BuildContext context,
  AppLocalizations l10n,
  CatalogItem item, {
  String? hide,
}) {
  final subtitle = item.subtitle;
  if (subtitle == null || subtitle.isEmpty) return null;
  final localized = formatCatalogLooseText(context, l10n, subtitle);
  if (hide == null || hide.isEmpty) return localized;
  final hideLabel = enumLabel(l10n, hide);
  final parts = localized
      .split(' · ')
      .map((part) => part.trim())
      .where(
        (part) =>
            part.isNotEmpty &&
            part != hide &&
            part != hideLabel &&
            part.toUpperCase() != hide.toUpperCase(),
      )
      .toList();
  if (parts.isEmpty) return null;
  return parts.join('\n');
}
