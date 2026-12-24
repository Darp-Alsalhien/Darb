import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'darb_card.dart';
import 'darb_metrics.dart';

/// Human-readable mosque invite codes extracted from API maps.
final class InviteCodeBundle {
  const InviteCodeBundle({
    this.admin,
    this.teacher,
    this.student,
  });

  final String? admin;
  final String? teacher;
  final String? student;

  bool get isEmpty =>
      (admin == null || admin!.isEmpty) &&
      (teacher == null || teacher!.isEmpty) &&
      (student == null || student!.isEmpty);

  String get copyText {
    return [
      if (admin != null && admin!.isNotEmpty) 'admin: $admin',
      if (teacher != null && teacher!.isNotEmpty) 'teacher: $teacher',
      if (student != null && student!.isNotEmpty) 'student: $student',
    ].join('\n');
  }

  factory InviteCodeBundle.fromMap(Map<String, dynamic>? raw) {
    if (raw == null) return const InviteCodeBundle();
    final nested = raw['mosque'];
    final source = nested is Map
        ? {...Map<String, dynamic>.from(nested), ...raw}
        : raw;
    return InviteCodeBundle(
      admin: _text(source['adminInviteCode'] ?? source['inviteCode']),
      teacher: _text(source['teacherInviteCode']),
      student: _text(source['studentInviteCode']),
    );
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }
}

/// Invite codes, each readable and individually copyable.
///
/// Usage: `InviteCodesCard(codes: mosque.inviteCodes)`
class InviteCodesCard extends StatelessWidget {
  const InviteCodesCard({required this.codes, super.key});

  final Map<String, dynamic>? codes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bundle = InviteCodeBundle.fromMap(codes);
    if (bundle.isEmpty) return const SizedBox.shrink();
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.inviteCodesTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: DarbSpace.sm),
          if (bundle.admin != null)
            _CodeRow(label: l10n.inviteCodeAdmin, code: bundle.admin!),
          if (bundle.teacher != null)
            _CodeRow(label: l10n.inviteCodeTeacher, code: bundle.teacher!),
          if (bundle.student != null)
            _CodeRow(label: l10n.inviteCodeStudent, code: bundle.student!),
        ],
      ),
    );
  }
}

class _CodeRow extends StatelessWidget {
  const _CodeRow({required this.label, required this.code});

  final String label;
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DarbSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: tokens.muted),
                ),
                const SizedBox(height: 2),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    code,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontFamily: 'monospace',
                          letterSpacing: 0.6,
                          color: tokens.ink,
                        ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.copyAction,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.codeCopied)),
              );
            },
            icon: const Icon(Icons.copy_outlined),
          ),
        ],
      ),
    );
  }
}
