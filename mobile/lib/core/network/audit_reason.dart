import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di.dart';
import '../../app/nav/role_nav.dart';
import '../../features/auth/presentation/session/auth_session_cubit.dart';
import '../../features/auth/presentation/session/auth_session_state.dart';
import '../../l10n/app_localizations.dart';

/// Holds the SUPER_ADMIN override reason attached to mutation requests.
final class AuditReasonHolder {
  String? reason;
}

/// SUPER_ADMIN mutations require an audit reason of at least 8 characters.
Future<bool> ensureAuditReason(BuildContext context) async {
  final role = context.read<AuthSessionCubit>().state.mapOrNull(
        authenticated: (s) => s.session.role,
      );
  if (normalizeRole(role ?? '') != 'SUPER_ADMIN') return true;

  final holder = getIt<AuditReasonHolder>();
  if ((holder.reason ?? '').trim().length >= 8) return true;

  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: holder.reason ?? '');
  final submitted = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.auditReasonTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l10n.auditReasonHint,
            filled: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.auditReasonSubmit),
          ),
        ],
      );
    },
  );
  controller.dispose();
  if (submitted == null || submitted.length < 8) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.auditReasonRequired)),
      );
    }
    return false;
  }
  holder.reason = submitted;
  return true;
}
