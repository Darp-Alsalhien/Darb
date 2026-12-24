import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/catalog_item.dart';

/// One catalog row, tuned to [destination]. Uses only [CatalogItem] values.
class CatalogListRow extends StatelessWidget {
  const CatalogListRow({
    required this.destination,
    required this.item,
    required this.onTap,
    this.currentUserId,
    super.key,
  });

  final AppDestination destination;
  final CatalogItem item;
  final VoidCallback? onTap;
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spec = catalogRowSpec(
      destination: destination,
      item: item,
      l10n: l10n,
      currentUserId: currentUserId,
    );
    return DarbTile(
      leading: spec.leading,
      title: spec.title,
      subtitle: spec.subtitle,
      trailing: spec.trailing,
      onTap: onTap,
      chevron: onTap != null,
    );
  }
}

class CatalogRowSpec {
  const CatalogRowSpec({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
}

CatalogRowSpec catalogRowSpec({
  required AppDestination destination,
  required CatalogItem item,
  required AppLocalizations l10n,
  String? currentUserId,
}) {
  final title = localizeCatalogText(l10n, item.title);
  final status = _statusOf(item);
  final pill = status == null
      ? null
      : StatusPill(label: enumLabel(l10n, status), tone: toneForStatus(status));
  final unread =
      destination == AppDestination.notifications &&
      (status ?? '').toUpperCase() != 'READ';

  switch (destination) {
    case AppDestination.students:
    case AppDestination.teachers:
    case AppDestination.mosqueAdmins:
    case AppDestination.parentStudents:
      return CatalogRowSpec(
        leading: DarbAvatar(name: title),
        title: title,
        subtitle: _quietSubtitle(l10n, item, hide: status),
        trailing: _peopleTrailing(destination, pill, status),
      );
    case AppDestination.attendance:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: _join([
          _localizedField(l10n, item, 'sessionDate'),
          _localizedField(l10n, item, 'circleName'),
        ]),
        trailing: pill,
      );
    case AppDestination.payments:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: _join([
          _amountLabel(item),
          _localizedField(l10n, item, 'dueDate'),
        ]),
        trailing: pill,
      );
    case AppDestination.progress:
      final surah = _field(item, 'surahNumber');
      final grade = _field(item, 'grade');
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.menu_book_outlined),
        title: surah == null ? title : l10n.surahTitle(surah),
        subtitle: _join([
          _ayahRange(item),
          _localizedField(l10n, item, 'studentName'),
          _localizedField(l10n, item, 'sessionDate'),
        ]),
        trailing: grade == null
            ? null
            : StatusPill(
                label: enumLabel(l10n, grade),
                tone: toneForStatus(grade),
              ),
      );
    case AppDestination.circles:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.groups_outlined),
        title: title,
        subtitle: _join([
          _field(item, 'teacherName'),
          _timeRange(item),
          _localizedField(l10n, item, 'level'),
        ]),
        trailing: pill,
      );
    case AppDestination.notifications:
      return CatalogRowSpec(
        leading: DarbIconBadge(
          icon: unread
              ? Icons.notifications_active_outlined
              : Icons.notifications_outlined,
          tone: unread ? StatusTone.warning : StatusTone.neutral,
        ),
        title: title,
        subtitle: _join([
          _field(item, 'body'),
          _localizedField(l10n, item, 'createdAt'),
        ]),
        trailing: unread
            ? StatusPill(
                label: l10n.notificationUnread,
                tone: StatusTone.warning,
              )
            : null,
      );
    case AppDestination.messages:
      final counterpart = _counterpartName(item, currentUserId) ?? title;
      return CatalogRowSpec(
        leading: DarbAvatar(name: counterpart),
        title: counterpart,
        subtitle: _join([
          _field(item, 'content') ?? (counterpart == title ? null : title),
          _localizedField(l10n, item, 'circleName'),
        ]),
      );
    case AppDestination.enrollments:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: _localizedField(l10n, item, 'circleName'),
        trailing: pill,
      );
    case AppDestination.achievements:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.workspace_premium_outlined),
        title: title,
        subtitle: _join([
          _achievementType(l10n, item),
          _field(item, 'studentName'),
        ]),
      );
    case AppDestination.mosques:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.account_balance_outlined),
        title: title,
        subtitle: _join([_field(item, 'city'), _field(item, 'country')]),
        trailing: pill,
      );
    case AppDestination.reports:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.assessment_outlined),
        title: title,
        subtitle: _join([
          _localizedField(l10n, item, 'type'),
          _localizedField(l10n, item, 'createdAt'),
        ]),
      );
    case AppDestination.admin:
    case AppDestination.profile:
    case AppDestination.home:
      return CatalogRowSpec(
        title: title,
        subtitle: _quietSubtitle(l10n, item, hide: status),
        trailing: pill,
      );
  }
}

Widget? _peopleTrailing(
  AppDestination destination,
  Widget? pill,
  String? status,
) {
  if (pill == null) return null;
  if (destination == AppDestination.students ||
      destination == AppDestination.mosqueAdmins) {
    final raw = (status ?? '').toUpperCase();
    if (raw == 'ACTIVE' || raw.isEmpty) return null;
    return pill;
  }
  return pill;
}

String? _statusOf(CatalogItem item) {
  final status = _field(item, 'status') ?? _field(item, 'membershipStatus');
  if (status == null || status.isEmpty) return null;
  return status;
}

String? _quietSubtitle(
  AppLocalizations l10n,
  CatalogItem item, {
  String? hide,
}) {
  final subtitle = item.subtitle;
  if (subtitle == null || subtitle.isEmpty) return null;
  final localized = localizeCatalogText(l10n, subtitle);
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
  return parts.join(' · ');
}

String? _field(CatalogItem item, String key) {
  final value = item.fields[key]?.trim();
  if (value == null || value.isEmpty) return null;
  return value;
}

String? _localizedField(AppLocalizations l10n, CatalogItem item, String key) {
  final value = _field(item, key);
  if (value == null) return null;
  return localizeCatalogText(l10n, value);
}

String? _amountLabel(CatalogItem item) {
  return _field(item, 'amount') ?? _field(item, 'amountPaid');
}

String? _ayahRange(CatalogItem item) {
  final from = _field(item, 'ayahFrom');
  final to = _field(item, 'ayahTo');
  if (from == null && to == null) return null;
  if (from != null && to != null) return '$from–$to';
  return from ?? to;
}

String? _timeRange(CatalogItem item) {
  final start = _field(item, 'startTime');
  final end = _field(item, 'endTime');
  if (start == null && end == null) return null;
  if (start != null && end != null) return '$start–$end';
  return start ?? end;
}

String? _achievementType(AppLocalizations l10n, CatalogItem item) {
  final type = _field(item, 'type') ?? _field(item, 'achievementType');
  if (type == null) return null;
  return achievementTypeLabel(l10n, type);
}

String? _counterpartName(CatalogItem item, String? me) {
  final senderId = _field(item, 'senderId');
  final receiverId = _field(item, 'receiverId');
  if (me != null && me.isNotEmpty) {
    if (senderId == me) return _field(item, 'receiverName');
    if (receiverId == me) return _field(item, 'senderName');
  }
  return _field(item, 'senderName') ?? _field(item, 'receiverName');
}

String? _join(List<String?> parts) {
  final kept = parts
      .whereType<String>()
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (kept.isEmpty) return null;
  return kept.join(' · ');
}

/// Compact filter control under a list title.
class CatalogFilterBar extends StatelessWidget {
  const CatalogFilterBar({
    required this.label,
    required this.valueLabel,
    required this.onTap,
    super.key,
  });

  final String label;
  final String valueLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DarbSpace.pageGutter,
        DarbSpace.xs,
        DarbSpace.pageGutter,
        DarbSpace.xs,
      ),
      child: Semantics(
        button: true,
        label: '$label, $valueLabel',
        child: ExcludeSemantics(
          child: Material(
            color: tokens.sunken,
            borderRadius: BorderRadius.circular(DarbRadius.control),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(DarbRadius.control),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    DarbSpace.md,
                    DarbSpace.xs,
                    DarbSpace.sm,
                    DarbSpace.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              label,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: tokens.muted),
                            ),
                            Text(
                              valueLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.expand_more, color: tokens.muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
