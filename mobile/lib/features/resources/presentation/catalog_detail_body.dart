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
    final title = localizeCatalogText(l10n, item.title);
    final status = item.fields['status'] ?? item.fields['membershipStatus'];
    final grade = item.fields['grade'];
    final pillRaw = (status != null && status.isNotEmpty)
        ? status
        : (destination == AppDestination.progress ? grade : null);
    final subtitle = _identitySubtitle(l10n, item, hide: pillRaw);
    final juz = destination == AppDestination.students
        ? int.tryParse(item.fields['memorizedJuz'] ?? '')
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _identityLeading(destination, title),
            const SizedBox(width: DarbSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.headlineSmall),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: DarbSpace.xxs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.muted,
                      ),
                    ),
                  ],
                  if (pillRaw != null && pillRaw.isNotEmpty) ...[
                    const SizedBox(height: DarbSpace.sm),
                    StatusPill(
                      label: enumLabel(l10n, pillRaw),
                      tone: toneForStatus(pillRaw),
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

class CatalogFactGroup extends StatelessWidget {
  const CatalogFactGroup({
    required this.item,
    required this.valueOf,
    super.key,
  });

  final CatalogItem item;
  final String Function(AppLocalizations l10n, String key, String value)
  valueOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final rows = item.fields.entries
        .where((entry) => !hideCatalogDetailField(entry.key, entry.value))
        .toList();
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    fieldLabel(l10n, entry.key),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: tokens.muted),
                  ),
                ),
                const SizedBox(width: DarbSpace.sm),
                Expanded(
                  flex: 3,
                  child: _FactValue(
                    fieldKey: entry.key,
                    value: valueOf(l10n, entry.key, entry.value),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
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
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: tokens.danger,
              side: BorderSide(color: tokens.danger),
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: onSecondary,
            child: Text(secondary, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: DarbSpace.sm),
        Expanded(child: primary),
      ],
    );
  }
}

class _FactValue extends StatelessWidget {
  const _FactValue({required this.fieldKey, required this.value});

  final String fieldKey;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ltr = _keepLtr(fieldKey);
    final text = Text(
      value,
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.bodyMedium,
    );
    if (!ltr) return text;
    return Directionality(textDirection: TextDirection.ltr, child: text);
  }
}

bool _keepLtr(String key) {
  final lower = key.toLowerCase();
  return lower.contains('email') ||
      lower.contains('phone') ||
      lower.contains('code') ||
      lower.contains('timezone') ||
      lower == 'nationalid';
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
