import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_fields.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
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
      context: context,
      destination: destination,
      item: item,
      l10n: l10n,
      currentUserId: currentUserId,
    );
    return _CatalogInkRow(
      leading: spec.leading,
      title: spec.title,
      subtitle: spec.subtitle,
      trailing: spec.trailing,
      pill: spec.pill,
      amount: spec.amount,
      onTap: onTap,
      emphasized: spec.emphasized,
      unread: spec.unread,
      quietTitle: destination == AppDestination.notifications && !spec.unread,
      chevron: onTap != null,
      subtitleMaxLines: spec.subtitleMaxLines,
      semanticsLabel: spec.semanticsLabel,
      statusLabel: spec.statusLabel ?? _rowStatusLabel(l10n, destination, item),
    );
  }
}

class CatalogRowSpec {
  const CatalogRowSpec({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.pill,
    this.amount,
    this.emphasized = false,
    this.unread = false,
    this.subtitleMaxLines = 2,
    this.semanticsLabel,
    this.statusLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? pill;
  final String? amount;
  final bool emphasized;
  final bool unread;
  final int subtitleMaxLines;
  final String? semanticsLabel;
  final String? statusLabel;
}

CatalogRowSpec catalogRowSpec({
  required BuildContext context,
  required AppDestination destination,
  required CatalogItem item,
  required AppLocalizations l10n,
  String? currentUserId,
}) {
  final title = _joinDots(localizeCatalogText(l10n, item.title)) ?? item.title;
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
      final subtitle = _peopleSubtitle(context, l10n, item, hide: status);
      return CatalogRowSpec(
        leading: DarbAvatar(name: title),
        title: title,
        subtitle: subtitle,
        pill: _peoplePill(destination, pill, status),
        subtitleMaxLines: _looksLikeEmail(subtitle) ? 1 : 2,
      );
    case AppDestination.attendance:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: _lines([
          formatCatalogField(
            context,
            'sessionDate',
            _field(item, 'sessionDate'),
          ),
          _field(item, 'circleName'),
        ]),
        pill: pill,
        subtitleMaxLines: 2,
      );
    case AppDestination.payments:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: formatCatalogField(
          context,
          'dueDate',
          _field(item, 'dueDate'),
        ),
        amount: _amountLabel(item),
        pill: pill,
        subtitleMaxLines: 1,
      );
    case AppDestination.progress:
      final surah = _field(item, 'surahNumber');
      final grade = _field(item, 'grade');
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.menu_book_outlined),
        title: surah == null ? title : l10n.surahTitle(surah),
        subtitle: _lines([
          formatAyahRange(l10n, item),
          _field(item, 'studentName'),
          formatCatalogField(
            context,
            'sessionDate',
            _field(item, 'sessionDate'),
          ),
        ]),
        pill: grade == null
            ? null
            : StatusPill(
                label: enumLabel(l10n, grade),
                tone: toneForStatus(grade),
              ),
        statusLabel: grade == null ? null : enumLabel(l10n, grade),
        subtitleMaxLines: 4,
      );
    case AppDestination.circles:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.groups_outlined),
        title: title,
        subtitle: _lines([
          _field(item, 'teacherName'),
          _timeRange(context, item),
        ]),
        pill: _activeQuietPill(pill, status),
        subtitleMaxLines: 2,
      );
    case AppDestination.notifications:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.notifications_outlined),
        title: title,
        subtitle: _lines([
          _field(item, 'body'),
          ...formatCatalogStampLines(
            context,
            'createdAt',
            _field(item, 'createdAt'),
          ),
        ]),
        unread: unread,
        emphasized: false,
        subtitleMaxLines: 4,
      );
    case AppDestination.messages:
      final counterpart = _counterpartName(item, currentUserId) ?? title;
      return CatalogRowSpec(
        leading: DarbAvatar(name: counterpart),
        title: counterpart,
        subtitle: _lines([
          _field(item, 'content') ?? (counterpart == title ? null : title),
          _field(item, 'circleName'),
        ]),
        subtitleMaxLines: 3,
      );
    case AppDestination.enrollments:
      return CatalogRowSpec(
        leading: DarbAvatar(name: _field(item, 'studentName') ?? title),
        title: _field(item, 'studentName') ?? title,
        subtitle: _field(item, 'circleName'),
        pill: pill,
      );
    case AppDestination.achievements:
      final rawTitle = _field(item, 'title');
      final family = _achievementType(l10n, item);
      final achieved =
          (rawTitle == null ? null : localizeCatalogText(l10n, rawTitle)) ??
          family ??
          localizeCatalogText(l10n, title);
      final student = _field(item, 'studentName');
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.workspace_premium_outlined),
        title: achieved,
        subtitle: _uniqueLines([
          student == achieved ? null : student,
          family == achieved ? null : family,
        ]),
        subtitleMaxLines: 3,
      );
    case AppDestination.mosques:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.account_balance_outlined),
        title: title,
        subtitle: _join([_field(item, 'city'), _countryLabel(item)]),
        pill: _activeQuietPill(pill, status),
        subtitleMaxLines: 1,
      );
    case AppDestination.reports:
      return CatalogRowSpec(
        leading: const DarbIconBadge(icon: Icons.assessment_outlined),
        title: title,
        subtitle: _lines([
          _localizedField(l10n, item, 'type'),
          ...formatCatalogStampLines(
            context,
            'createdAt',
            _field(item, 'createdAt'),
          ),
        ]),
        subtitleMaxLines: 3,
      );
    case AppDestination.admin:
    case AppDestination.profile:
    case AppDestination.home:
      return CatalogRowSpec(
        title: title,
        subtitle: _quietSubtitle(context, l10n, item, hide: status),
        pill: pill,
      );
  }
}

Widget? _peoplePill(AppDestination destination, Widget? pill, String? status) {
  if (pill == null) return null;
  if (destination == AppDestination.students ||
      destination == AppDestination.mosqueAdmins) {
    return _activeQuietPill(pill, status);
  }
  return pill;
}

Widget? _activeQuietPill(Widget? pill, String? status) {
  if (pill == null) return null;
  final raw = (status ?? '').toUpperCase();
  if (raw == 'ACTIVE' || raw.isEmpty) return null;
  return pill;
}

String? _rowStatusLabel(
  AppLocalizations l10n,
  AppDestination destination,
  CatalogItem item,
) {
  if (destination == AppDestination.notifications) {
    final status = (_statusOf(item) ?? '').toUpperCase();
    if (status != 'READ') return l10n.notificationUnread;
    return null;
  }
  if (destination == AppDestination.messages) return null;
  if (destination == AppDestination.progress) {
    final grade = _field(item, 'grade');
    return grade == null ? null : enumLabel(l10n, grade);
  }
  final status = _statusOf(item);
  if (status == null) return null;
  return enumLabel(l10n, status);
}

String? _statusOf(CatalogItem item) {
  final status = _field(item, 'status') ?? _field(item, 'membershipStatus');
  if (status == null || status.isEmpty) return null;
  return status;
}

String? _peopleSubtitle(
  BuildContext context,
  AppLocalizations l10n,
  CatalogItem item, {
  String? hide,
}) {
  final email = _field(item, 'email');
  if (email != null) return email;
  return _quietSubtitle(context, l10n, item, hide: hide);
}

String? _quietSubtitle(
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
      .split(RegExp(r'\s*·\s*'))
      .map((part) => part.trim())
      .where(
        (part) =>
            part.isNotEmpty &&
            part != '·' &&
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

String? formatAyahRange(AppLocalizations l10n, CatalogItem item) {
  final from = _field(item, 'ayahFrom');
  final to = _field(item, 'ayahTo');
  if (from == null && to == null) return null;
  final start = from ?? to!;
  final end = to ?? from!;
  return l10n.ayahRange('\u2066$start–$end\u2069');
}

String? _timeRange(BuildContext context, CatalogItem item) {
  final start = formatCatalogField(
    context,
    'startTime',
    _field(item, 'startTime'),
  );
  final end = formatCatalogField(context, 'endTime', _field(item, 'endTime'));
  if (start == null && end == null) return null;
  if (start != null && end != null) {
    return '\u2066$start\u2013$end\u2069';
  }
  return start ?? end;
}

String? _countryLabel(CatalogItem item) {
  return _field(item, 'country') ?? _field(item, 'addressCountry');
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

String? _joinDots(String? value) {
  if (value == null) return null;
  final parts = value
      .split(RegExp(r'\s*·\s*'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && part != '·')
      .toList();
  if (parts.isEmpty) return null;
  return parts.join(' · ');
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

String? _lines(List<String?> parts) {
  final kept = parts
      .whereType<String>()
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (kept.isEmpty) return null;
  return kept.join('\n');
}

String? _uniqueLines(List<String?> parts) {
  final kept = <String>[];
  for (final part in parts) {
    final value = part?.trim();
    if (value == null || value.isEmpty || kept.contains(value)) continue;
    kept.add(value);
  }
  if (kept.isEmpty) return null;
  return kept.join('\n');
}

bool _looksLikeEmail(String? value) =>
    value != null && value.contains('@') && !value.contains(' ');

/// Locale date, datetime, or HH:mm. Falls back to [raw] when parsing fails.
String? formatCatalogField(BuildContext context, String key, String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  return formatCatalogLoose(context, raw, key: key);
}

String formatCatalogLoose(BuildContext context, String raw, {String? key}) {
  final text = raw.trim();
  if (text.isEmpty) return raw;
  final locale = Localizations.localeOf(context).toString();
  final lower = (key ?? '').toLowerCase();

  final timeMatch = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$')
      .firstMatch(text);
  if (timeMatch != null) {
    final hour = int.parse(timeMatch.group(1)!);
    final minute = int.parse(timeMatch.group(2)!);
    if (hour <= 23 && minute <= 59) {
      return '\u2066${_clock(hour, minute)}\u2069';
    }
  }

  final dateOnly = parseIsoDate(text);
  if (dateOnly != null) {
    return _unbroken(DateFormat.yMMMd(locale).format(dateOnly));
  }

  final parsed = DateTime.tryParse(text);
  if (parsed != null &&
      (text.contains('T') ||
          text.contains(' ') ||
          lower.endsWith('at') ||
          lower.contains('date') ||
          lower.contains('login'))) {
    final local = parsed.toLocal();
    final date = DateFormat.yMMMd(locale).format(local);
    if (text.contains('T') ||
        RegExp(r'\d{2}:\d{2}').hasMatch(text) ||
        lower.endsWith('at')) {
      return '${_unbroken(date)}\n${_clock(local.hour, local.minute)}';
    }
    return _unbroken(date);
  }

  final mapperStamp = RegExp(
    r'^(\d{4}-\d{2}-\d{2})(?:[ T](\d{2}:\d{2})(?::\d{2})?)?$',
  ).firstMatch(text);
  if (mapperStamp != null) {
    final date = parseIsoDate(mapperStamp.group(1)!);
    if (date != null) {
      final formatted = DateFormat.yMMMd(locale).format(date);
      final time = mapperStamp.group(2);
      if (time == null) return _unbroken(formatted);
      final parsedTime = parseIsoTime(time);
      if (parsedTime == null) {
        return '${_unbroken(formatted)}\n$time';
      }
      return '${_unbroken(formatted)}\n${_clock(parsedTime.hour, parsedTime.minute)}';
    }
  }

  return raw;
}

String _unbroken(String value) => value.replaceAll(' ', '\u00A0');

String _clock(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

List<String> formatCatalogStampLines(
  BuildContext context,
  String key,
  String? raw,
) {
  final formatted = formatCatalogField(context, key, raw);
  if (formatted == null || formatted.isEmpty) return const [];
  return formatted
      .split('\n')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
}

String formatCatalogLooseText(
  BuildContext context,
  AppLocalizations l10n,
  String text,
) {
  if (text.contains('\n')) {
    return text
        .split('\n')
        .map((part) => formatCatalogLooseText(context, l10n, part.trim()))
        .where((part) => part.isNotEmpty)
        .join('\n');
  }
  if (text.contains('·')) {
    final parts = text
        .split(RegExp(r'\s*·\s*'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty && part != '·')
        .map((part) => formatCatalogLooseText(context, l10n, part))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isNotEmpty) return parts.join(' · ');
  }
  final formatted = formatCatalogLoose(context, text);
  if (formatted != text) return formatted;
  return localizeCatalogText(l10n, text);
}

String formatDaysOfWeek(AppLocalizations l10n, String raw) {
  final codes = raw
      .split(RegExp(r'[, ]+'))
      .map((part) => part.trim().toUpperCase())
      .where((part) => part.isNotEmpty)
      .toList();
  if (codes.isEmpty) return raw;
  return codes
      .map(
        (code) => switch (code) {
          'SUN' => l10n.daySunShort,
          'MON' => l10n.dayMonShort,
          'TUE' => l10n.dayTueShort,
          'WED' => l10n.dayWedShort,
          'THU' => l10n.dayThuShort,
          'FRI' => l10n.dayFriShort,
          'SAT' => l10n.daySatShort,
          _ => code,
        },
      )
      .join(', ');
}

class _CatalogInkRow extends StatelessWidget {
  const _CatalogInkRow({
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.pill,
    this.amount,
    this.onTap,
    this.chevron = false,
    this.emphasized = false,
    this.unread = false,
    this.quietTitle = false,
    this.subtitleMaxLines = 2,
    this.semanticsLabel,
    this.statusLabel,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? pill;
  final String? amount;
  final VoidCallback? onTap;
  final bool chevron;
  final bool emphasized;
  final bool unread;
  final bool quietTitle;
  final int subtitleMaxLines;
  final String? semanticsLabel;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final titleWeight = unread
        ? FontWeight.w600
        : quietTitle
        ? FontWeight.w400
        : (emphasized ? FontWeight.w700 : FontWeight.w600);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.md,
          DarbSpace.sm,
          DarbSpace.md,
          DarbSpace.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tight =
                constraints.maxWidth < 340 || scale > 1.05 || amount != null;
            final showChevron = chevron && !tight;
            final stackPill =
                pill != null &&
                (tight || constraints.maxWidth < 480 || scale > 1.05);
            final inlinePill = pill != null && !stackPill;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: leading!,
                  ),
                  const SizedBox(width: DarbSpace.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (unread) ...[
                            const Padding(
                              padding: EdgeInsetsDirectional.only(top: 6),
                              child: Nuqta(size: 8),
                            ),
                            const SizedBox(width: DarbSpace.xs),
                          ],
                          Expanded(
                            child: _ReadingStartText(
                              title,
                              maxLines: 3,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: tokens.ink,
                                fontWeight: titleWeight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        _SubtitleLines(
                          text: subtitle!,
                          maxLines: subtitleMaxLines,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.muted,
                          ),
                        ),
                      ],
                      if (stackPill) ...[
                        const SizedBox(height: DarbSpace.xs),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: pill,
                        ),
                      ],
                    ],
                  ),
                ),
                if (amount != null) ...[
                  const SizedBox(width: DarbSpace.sm),
                  Text(
                    amount!,
                    maxLines: 1,
                    softWrap: false,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: tokens.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
                if (inlinePill) ...[const SizedBox(width: DarbSpace.xs), pill!],
                if (trailing != null) ...[
                  const SizedBox(width: DarbSpace.xs),
                  trailing!,
                ],
                if (showChevron)
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.chevron_right,
                        color: tokens.muted,
                        size: 22,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );

    final announced = [
      title,
      if (subtitle != null && subtitle!.isNotEmpty)
        subtitle!.replaceAll('\n', ', '),
      if (amount != null) amount,
      if (statusLabel != null && statusLabel!.isNotEmpty) statusLabel,
    ].whereType<String>().join(', ');

    final content = onTap == null
        ? row
        : Material(
            color: Colors.transparent,
            child: InkWell(onTap: onTap, child: row),
          );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel ?? announced,
      onTap: onTap,
      excludeSemantics: true,
      child: content,
    );
  }
}

class _SubtitleLines extends StatelessWidget {
  const _SubtitleLines({
    required this.text,
    required this.maxLines,
    required this.style,
  });

  final String text;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const SizedBox.shrink();
    if (lines.length == 1) {
      return _line(lines.first, maxLines);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final line in lines.take(maxLines)) _line(line, 2)],
    );
  }

  Widget _line(String line, int maxLines) {
    final temporal = _looksTemporal(line);
    final date = _looksDate(line);
    final email = line.contains('@') && !line.contains(' ');
    final cleaned = temporal
        ? line.replaceAll(RegExp(r'[\u2066-\u2069\u200E\u200F]'), '')
        : line;
    final oneLine = email || temporal || date;
    return _ReadingStartText(
      cleaned,
      maxLines: oneLine ? 1 : maxLines,
      forceLtr: temporal || email,
      style: style,
    );
  }
}

class _ReadingStartText extends StatelessWidget {
  const _ReadingStartText(
    this.text, {
    this.style,
    this.maxLines = 3,
    this.forceLtr = false,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    final latin =
        forceLtr ||
        (text.contains('@') && !text.contains(' ')) ||
        _looksLatinOnly(text) ||
        _looksNumericToken(text);
    final ltr = latin || forceLtr;
    final rtl = ambient == TextDirection.rtl;
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        softWrap: maxLines > 1,
        textAlign: rtl ? TextAlign.right : TextAlign.left,
        textDirection: ltr ? TextDirection.ltr : ambient,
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
  final text = line.trim();
  if (text.isEmpty) return false;
  return RegExp(
    r'^[0-9\u0660-\u0669\u06F0-\u06F9]+([.:/\-][0-9\u0660-\u0669\u06F0-\u06F9]+)*$',
  ).hasMatch(text);
}

bool _looksTemporal(String line) {
  final text = line
      .replaceAll(RegExp(r'[\u2066-\u2069\u200E\u200F\u00A0]'), '')
      .trim();
  return RegExp(
    r'^[0-9\u0660-\u0669\u06F0-\u06F9]{1,2}:[0-9\u0660-\u0669\u06F0-\u06F9]{2}(?:\s*[–-]\s*[0-9\u0660-\u0669\u06F0-\u06F9]{1,2}:[0-9\u0660-\u0669\u06F0-\u06F9]{2})?$',
  ).hasMatch(text);
}

bool _looksDate(String line) {
  final text = line.trim();
  if (text.isEmpty) return false;
  if (line.contains('\u00A0') &&
      RegExp(r'[0-9\u0660-\u0669\u06F0-\u06F9]').hasMatch(text)) {
    return true;
  }
  const digit = r'0-9\u0660-\u0669\u06F0-\u06F9';
  return RegExp('^[$digit]{1,4}[./\\-][$digit]{1,2}[./\\-][$digit]{1,4}\$')
      .hasMatch(text);
}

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
