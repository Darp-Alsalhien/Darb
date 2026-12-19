import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme_tokens.dart';
import '../../l10n/app_localizations.dart';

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

class InviteCodesCard extends StatelessWidget {
  const InviteCodesCard({required this.codes, super.key});

  final Map<String, dynamic>? codes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final bundle = InviteCodeBundle.fromMap(codes);
    if (bundle.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.inviteCodesTitle,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (bundle.admin != null)
            Text('${l10n.inviteCodeAdmin}: ${bundle.admin}'),
          if (bundle.teacher != null)
            Text('${l10n.inviteCodeTeacher}: ${bundle.teacher}'),
          if (bundle.student != null)
            Text('${l10n.inviteCodeStudent}: ${bundle.student}'),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: bundle.copyText)),
              child: Text(l10n.copyAction),
            ),
          ),
        ],
      ),
    );
  }
}
