import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/nav/role_nav.dart';
import '../../features/auth/presentation/session/auth_session_cubit.dart';
import '../../features/auth/presentation/session/auth_session_state.dart';
import '../../features/lookups/domain/entities/lookup_option.dart';
import '../../features/lookups/domain/repositories/lookup_repository.dart';
import '../../features/workspace/presentation/mosque_context_cubit.dart';
import '../../features/workspace/presentation/workspace_cubit.dart';
import '../../features/workspace/presentation/workspace_state.dart';
import '../../l10n/app_localizations.dart';
import '../../app/di.dart';
import 'entity_picker_field.dart';

String? currentMosqueId(BuildContext context) {
  return context.read<MosqueContextCubit>().state ??
      context
          .read<WorkspaceCubit>()
          .state
          .mapOrNull(ready: (s) => s.profile?.mosqueId);
}

String currentRole(BuildContext context) {
  return context.read<AuthSessionCubit>().state.mapOrNull(
        authenticated: (s) => s.session.role,
      ) ??
      '';
}

bool needsMosquePicker(BuildContext context) {
  return normalizeRole(currentRole(context)) == 'SUPER_ADMIN' ||
      currentMosqueId(context) == null;
}

Future<List<LookupOption>> loadMosqueOptions() {
  return getIt<LookupRepository>().mosques();
}

void showRequiredSnack(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
  );
}

bool isIsoLocalDate(String value) {
  final trimmed = value.trim();
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) return false;
  final parsed = DateTime.tryParse(trimmed);
  if (parsed == null) return false;
  final year = parsed.year.toString().padLeft(4, '0');
  final month = parsed.month.toString().padLeft(2, '0');
  final day = parsed.day.toString().padLeft(2, '0');
  return '$year-$month-$day' == trimmed;
}

void showInvalidDateSnack(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).invalidDate)),
  );
}

List<LookupOption> scopedLookups(
  List<LookupOption> options,
  String? mosqueId,
) {
  if (mosqueId == null || mosqueId.isEmpty) return options;
  final filtered = options.where((option) {
    final id = option.extra['mosqueId'];
    return id != null && id.isNotEmpty && id == mosqueId;
  }).toList(growable: false);
  return filtered;
}

LookupOption? firstActiveEnrollment(
  List<LookupOption> enrollments, {
  Set<String>? circleIds,
}) {
  if (circleIds != null && circleIds.isEmpty) return null;
  for (final enrollment in enrollments) {
    final status =
        (enrollment.extra['status'] ?? enrollment.subtitle ?? 'ACTIVE')
            .toUpperCase();
    if (status != 'ACTIVE') continue;
    final circleId = enrollment.extra['circleId'];
    if (circleIds != null &&
        (circleId == null || !circleIds.contains(circleId))) {
      continue;
    }
    return enrollment;
  }
  return null;
}

class MosqueScopePicker extends StatelessWidget {
  const MosqueScopePicker({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<LookupOption> options;
  final String? value;
  final ValueChanged<LookupOption?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    return EntityPickerField(
      label: AppLocalizations.of(context).fieldMosque,
      options: options,
      value: value,
      onChanged: (option) {
        if (option != null) {
          context.read<MosqueContextCubit>().select(option.id);
        }
        onChanged(option);
      },
    );
  }
}
