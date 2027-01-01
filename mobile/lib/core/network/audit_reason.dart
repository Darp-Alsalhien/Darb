import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/nav/role_nav.dart';
import '../../features/auth/presentation/session/auth_session_cubit.dart';
import '../../features/auth/presentation/session/auth_session_state.dart';
import '../../l10n/app_localizations.dart';
import '../ui/darb_metrics.dart';

const kAuditReasonMin = 8;
const kAuditReasonMax = 500;

/// `X-Audit-Reason` for a DELETE, which has no body. Headers cannot carry
/// Arabic, so the text is percent-encoded UTF-8 (RFC 8187).
String auditReasonHeader(String reason) =>
    "UTF-8''${Uri.encodeComponent(reason)}";

/// What one save sends. [reason] is null for everyone but a super admin.
final class AuditAnswer {
  const AuditAnswer([this.reason]);

  final String? reason;
}

/// Asks a super admin why, once for the save that follows. Nothing is kept:
/// the next save asks again. Null means the save was cancelled.
///
/// Only for mosque admins and parent links (POST, PUT, DELETE) and for
/// enrollments and attendance records (PUT).
Future<AuditAnswer?> askAuditReason(BuildContext context) async {
  final role = context.read<AuthSessionCubit>().state.mapOrNull(
    authenticated: (s) => s.session.role,
  );
  if (normalizeRole(role ?? '') != 'SUPER_ADMIN') return const AuditAnswer();
  final reason = await showDialog<String>(
    context: context,
    builder: (_) => const _AuditReasonDialog(),
  );
  return reason == null ? null : AuditAnswer(reason);
}

class _AuditReasonDialog extends StatefulWidget {
  const _AuditReasonDialog();

  @override
  State<_AuditReasonDialog> createState() => _AuditReasonDialogState();
}

class _AuditReasonDialogState extends State<_AuditReasonDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _check(AppLocalizations l10n, String reason) {
    if (reason.length < kAuditReasonMin) {
      return l10n.auditReasonTooShort(kAuditReasonMin);
    }
    if (reason.length > kAuditReasonMax) {
      return l10n.auditReasonTooLong(kAuditReasonMax);
    }
    return null;
  }

  void _submit() {
    final reason = _text.text.trim();
    final error = _check(AppLocalizations.of(context), reason);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(DarbSpace.md),
      title: Text(l10n.auditReasonTitle),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.auditReasonWhy),
            const SizedBox(height: DarbSpace.sm),
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: l10n.auditReasonHint,
                hintMaxLines: 3,
                errorText: _error,
                errorMaxLines: 4,
                filled: true,
              ),
              onChanged: (value) {
                if (_error == null) return;
                setState(() => _error = _check(l10n, value.trim()));
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.auditReasonSubmit)),
      ],
    );
  }
}
