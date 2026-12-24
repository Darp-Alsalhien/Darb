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
        ? int.tryParse((item.fields['memorizedJuz'] ?? '').trim())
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
                    _ReadingEdgeText(
                      identity.amount!,
                      forceLtr: true,
                      maxLines: 1,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: DarbSpace.xxs),
                    Semantics(
                      header: true,
                      child: _ReadingEdgeText(
                        identity.title,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ] else
                    Semantics(
                      header: true,
                      child: _ReadingEdgeText(
                        identity.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  if (identity.subtitle != null) ...[
                    const SizedBox(height: DarbSpace.xxs),
                    _ReadingEdgeText(
                      identity.subtitle!,
                      maxLines: identity.subtitle!.contains('@') ? 1 : 3,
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
                          : _statusLabel(l10n, identity.pillRaw!),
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
    this.amount,
    this.pillRaw,
    this.shownKeys = const {},
  });

  final String title;
  final String? subtitle;
  final String? amount;
  final String? pillRaw;
  final Set<String> shownKeys;
}

const _identitySourceKeys = <String>{
  'parentName',
  'studentName',
  'fullName',
  'name',
  'userName',
  'userFullName',
  'title',
  'subject',
  'summary',
  'content',
  'mosqueName',
  'email',
  'circleName',
  'status',
  'membershipStatus',
  'grade',
  'kind',
  'teacherName',
  'sessionDate',
  'amount',
  'role',
  'city',
  'absenceReason',
  'level',
  'startTime',
  'dueDate',
};

String? _nonEmpty(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

Set<String> _fieldKeysWithValue(
  CatalogItem item,
  Iterable<String> keys,
  Object? value,
) {
  final target = value?.toString().trim();
  if (target == null || target.isEmpty) return <String>{};
  return {
    for (final key in keys)
      if ((item.fields[key] ?? '').trim() == target) key,
  };
}

Iterable<String> _titleParts(CatalogItem item) => item.title
    .split(' → ')
    .map((part) => part.trim())
    .where((part) => part.isNotEmpty);

Iterable<String> _subtitleRawParts(CatalogItem item) => (item.subtitle ?? '')
    .split(' · ')
    .map((part) => part.trim())
    .where((part) => part.isNotEmpty);

CatalogIdentity catalogIdentity(
  BuildContext context,
  AppLocalizations l10n,
  AppDestination destination,
  CatalogItem item,
) {
  String? status() =>
      _nonEmpty(item.fields['status']) ??
      _nonEmpty(item.fields['membershipStatus']);

  if (destination == AppDestination.payments) {
    final amountKey = _nonEmpty(item.fields['amount']) != null
        ? 'amount'
        : (_nonEmpty(item.fields['amountPaid']) != null ? 'amountPaid' : null);
    final amount = amountKey == null ? null : _nonEmpty(item.fields[amountKey]);
    final studentName = _nonEmpty(item.fields['studentName']);
    final title = studentName ?? localizeCatalogText(l10n, item.title);
    final due = formatCatalogField(context, 'dueDate', item.fields['dueDate']);
    final pillRaw = status();
    final shownKeys = <String>{
      ?amountKey,
      if (studentName != null) 'studentName',
      if (due != null) 'dueDate',
      ..._fieldKeysWithValue(item, const [
        'status',
        'membershipStatus',
      ], pillRaw),
    };
    if (studentName == null) {
      shownKeys.addAll(
        _fieldKeysWithValue(item, _identitySourceKeys, item.title),
      );
    }
    return CatalogIdentity(
      title: title,
      amount: amount,
      subtitle: due,
      pillRaw: pillRaw,
      shownKeys: shownKeys,
    );
  }

  if (destination == AppDestination.progress) {
    final surah = _nonEmpty(item.fields['surahNumber']);
    final range = formatAyahRange(l10n, item);
    final baseTitle = surah == null
        ? localizeCatalogText(l10n, item.title)
        : l10n.surahTitle(surah);
    final title = range == null ? baseTitle : '$baseTitle · $range';
    final student = _nonEmpty(item.fields['studentName']);
    final grade = _nonEmpty(item.fields['grade']);
    final pillRaw = status() ?? grade;
    final shownKeys = <String>{
      if (surah != null) 'surahNumber',
      if (range != null) ...const ['ayahFrom', 'ayahTo'],
      if (student != null) 'studentName',
      ..._fieldKeysWithValue(item, const [
        'status',
        'membershipStatus',
        'grade',
      ], pillRaw),
    };
    if (surah == null) {
      shownKeys.addAll(
        _fieldKeysWithValue(item, _identitySourceKeys, item.title),
      );
    }
    return CatalogIdentity(
      title: title,
      subtitle: student,
      pillRaw: pillRaw,
      shownKeys: shownKeys,
    );
  }

  if (destination == AppDestination.achievements) {
    final titleField = _nonEmpty(item.fields['title']);
    final type =
        _nonEmpty(item.fields['type']) ??
        _nonEmpty(item.fields['achievementType']);
    final title =
        titleField ??
        (type == null
            ? localizeCatalogText(l10n, item.title)
            : achievementTypeLabel(l10n, type));
    final student = _nonEmpty(item.fields['studentName']);
    final shownKeys = <String>{
      if (titleField != null) 'title',
      if (student != null) 'studentName',
      ..._fieldKeysWithValue(item, const ['type', 'achievementType'], type),
    };
    if (titleField == null && type == null) {
      shownKeys.addAll(
        _fieldKeysWithValue(item, _identitySourceKeys, item.title),
      );
    }
    return CatalogIdentity(
      title: title,
      subtitle: student,
      pillRaw: type,
      shownKeys: shownKeys,
    );
  }

  final pillRaw = status();
  final title = localizeCatalogText(l10n, item.title);
  final subtitle = _identitySubtitle(context, l10n, item, hide: pillRaw);
  final shownKeys = <String>{
    ..._fieldKeysWithValue(item, _identitySourceKeys, item.title),
    for (final part in [..._titleParts(item), ..._subtitleRawParts(item)])
      ..._fieldKeysWithValue(item, _identitySourceKeys, part),
    ..._fieldKeysWithValue(item, const ['status', 'membershipStatus'], pillRaw),
  };
  return CatalogIdentity(
    title: title,
    subtitle: subtitle,
    pillRaw: pillRaw,
    shownKeys: shownKeys,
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
  final String Function(
    BuildContext context,
    AppLocalizations l10n,
    String key,
    String value,
  )
  valueOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final identity = catalogIdentity(context, l10n, destination, item);
    final stackFacts =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.15;
    final rows = <({String key, String label, String value})>[];
    for (final entry in item.fields.entries) {
      if (hideCatalogDetailField(entry.key, entry.value)) continue;
      if (identity.shownKeys.contains(entry.key)) continue;
      if (destination == AppDestination.students &&
          entry.key == 'memorizedJuz' &&
          int.tryParse(entry.value.trim()) != null) {
        continue;
      }
      if (entry.value.trim().isEmpty) continue;
      rows.add((
        key: entry.key,
        label: catalogFieldLabel(l10n, entry.key),
        value: valueOf(context, l10n, entry.key, entry.value),
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return DarbGroup(
      title: l10n.sectionDetails,
      children: [
        for (final row in rows)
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
                        row.label,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: 2),
                      _FactValue(fieldKey: row.key, value: row.value),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          row.label,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: tokens.muted),
                        ),
                      ),
                      const SizedBox(width: DarbSpace.sm),
                      Expanded(
                        flex: 3,
                        child: _FactValue(fieldKey: row.key, value: row.value),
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
    'mosqueName' || 'pendingMosqueName' => l10n.fieldMosqueName,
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
    'updatedAt' => l10n.fieldUpdatedAt,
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
  return l10n.fieldOther;
}

String catalogFieldValue(
  BuildContext context,
  AppLocalizations l10n,
  String key,
  String value,
) {
  if (value.trim().isEmpty) return value;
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
      _ => _statusLabel(l10n, value),
    };
  }
  if (key == 'relationship') {
    return switch (value.toUpperCase()) {
      'FATHER' => l10n.relationshipFather,
      'MOTHER' => l10n.relationshipMother,
      'GUARDIAN' => l10n.relationshipGuardian,
      'OTHER' => l10n.relationshipOther,
      _ => _statusLabel(l10n, value),
    };
  }
  if (key == 'role' || key == 'requestedRole') {
    return switch (value.toUpperCase()) {
      'MOSQUE_ADMIN' => l10n.roleMosqueAdmin,
      'SUPER_ADMIN' => l10n.roleSuperAdmin,
      'TEACHER' => l10n.joinRoleTeacher,
      'STUDENT' => l10n.joinRoleStudent,
      'PARENT' => l10n.joinRoleParent,
      _ => _statusLabel(l10n, value),
    };
  }
  final lower = value.toLowerCase();
  if (lower == 'true') return l10n.valueYes;
  if (lower == 'false') return l10n.valueNo;
  return _statusLabel(l10n, value);
}

String _statusLabel(AppLocalizations l10n, String value) {
  return switch (value.trim().toUpperCase()) {
    'READ' => l10n.statusRead,
    'DELIVERED' => l10n.statusDelivered,
    'FAILED' => l10n.statusFailed,
    'WITHDRAWN' => l10n.statusWithdrawn,
    _ => enumLabel(l10n, value),
  };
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
    final primaryStyle = FilledButton.styleFrom(
      backgroundColor: tokens.lantern,
      foregroundColor: tokens.onLantern,
      minimumSize: const Size.fromHeight(52),
    );
    if (secondary == null || onSecondary == null) {
      return FilledButton(
        style: primaryStyle,
        onPressed: onPrimary,
        child: Text(primaryLabel, textAlign: TextAlign.center),
      );
    }
    final primary = FilledButton(
      style: primaryStyle,
      onPressed: onPrimary,
      child: _barLabel(primaryLabel),
    );
    final reject = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.danger,
        side: BorderSide(color: tokens.danger),
        minimumSize: const Size.fromHeight(52),
      ),
      onPressed: onSecondary,
      child: _barLabel(secondary),
    );
    final stack = catalogPrimaryBarStacks(
      context,
      primaryLabel: primaryLabel,
      secondaryLabel: secondary,
    );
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

bool catalogPrimaryBarStacks(
  BuildContext context, {
  required String primaryLabel,
  required String secondaryLabel,
}) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 360) return true;
  final scaler = MediaQuery.textScalerOf(context);
  final style = Theme.of(context).textTheme.labelLarge ?? const TextStyle();
  final direction = Directionality.of(context);
  double labelWidth(String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final value = painter.width;
    painter.dispose();
    return value;
  }

  const buttonHorizontalPadding = 24.0 * 2;
  final available = width - DarbSpace.pageGutter * 2;
  final half = (available - DarbSpace.sm) / 2;
  return labelWidth(primaryLabel) + buttonHorizontalPadding > half ||
      labelWidth(secondaryLabel) + buttonHorizontalPadding > half;
}

Widget _barLabel(String text) {
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
    ),
  );
}

class _FactValue extends StatelessWidget {
  const _FactValue({required this.fieldKey, required this.value});

  final String fieldKey;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ltr = _keepLtr(fieldKey);
    final lines = value.split('\n');
    if (lines.length == 1) {
      return _ReadingEdgeText(
        value,
        maxLines: ltr ? 1 : 4,
        forceLtr: ltr,
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          _ReadingEdgeText(
            line,
            maxLines: 1,
            forceLtr: ltr || _looksNumericToken(line),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
      ],
    );
  }
}

class _ReadingEdgeText extends StatelessWidget {
  const _ReadingEdgeText(
    this.text, {
    this.style,
    this.maxLines = 4,
    this.forceLtr = false,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final latin =
        forceLtr ||
        (text.contains('@') && !text.contains(' ')) ||
        _looksLatinOnly(text) ||
        _looksNumericToken(text);
    final ltr = latin || forceLtr;
    final rtl = direction == TextDirection.rtl;
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        softWrap: maxLines > 1,
        textAlign: rtl ? TextAlign.right : TextAlign.left,
        textDirection: ltr ? TextDirection.ltr : direction,
        style: style,
      ),
    );
  }
}

bool _looksLatinOnly(String line) {
  var latin = false;
  for (final rune in line.runes) {
    if ((rune >= 0x0590 && rune <= 0x08FF) ||
        (rune >= 0xFB1D && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return false;
    }
    if ((rune >= 0x0041 && rune <= 0x005A) ||
        (rune >= 0x0061 && rune <= 0x007A) ||
        (rune >= 0x00C0 && rune <= 0x024F)) {
      latin = true;
    }
  }
  return latin;
}

bool _looksNumericToken(String line) {
  final text = line
      .replaceAll(RegExp(r'[\u2066-\u2069\u200E\u200F\u00A0]'), '')
      .trim();
  if (text.isEmpty) return false;
  return RegExp(
    r'^[0-9\u0660-\u0669\u06F0-\u06F9]+([.:/\-][0-9\u0660-\u0669\u06F0-\u06F9]+)*$',
  ).hasMatch(text);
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
