import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/audit_reason.dart';
import '../../../core/l10n/catalog_detail_fields.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../mosques/presentation/mosque_desk_actions.dart';
import '../../workspace/presentation/selected_child_cubit.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../domain/repositories/resources_repository.dart';
import 'resource_detail_cubit.dart';
import 'resource_detail_state.dart';

class ResourceDetailPage extends StatelessWidget {
  const ResourceDetailPage({
    required this.destination,
    required this.id,
    super.key,
  });

  final AppDestination destination;
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      builder: (context, workspaceState) {
        final profile = workspaceState.mapOrNull(ready: (s) => s.profile);
        final role = context.select<AuthSessionCubit, String>(
          (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
        );
        return BlocProvider(
          create: (_) => ResourceDetailCubit(
            repository: getIt<ResourcesRepository>(),
            destination: destination,
            id: id,
            profile: profile,
            role: role,
          )..load(),
          child: _ResourceDetailView(
            destination: destination,
            id: id,
          ),
        );
      },
    );
  }
}

final _markedInboxIds = <String>{};

class _ResourceDetailView extends StatelessWidget {
  const _ResourceDetailView({
    required this.destination,
    required this.id,
  });

  final AppDestination destination;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final showExcuse = destination == AppDestination.attendance &&
        roleCanSubmitExcuse(role);
    final showEdit = roleCanMutateStaff(role) &&
        (destination == AppDestination.attendance ||
            destination == AppDestination.progress);
    final canAdmin = kCircleMutateRoles.contains(normalizeRole(role));

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.detailsTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: BlocBuilder<ResourceDetailCubit, ResourceDetailState>(
        builder: (context, state) {
          return state.when(
            loading: () => const Center(child: NuqtaLoader()),
            error: (message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(message, textAlign: TextAlign.center),
              ),
            ),
            ready: (item) {
              if (_markedInboxIds.add('$destination-$id')) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _markInboxRead(context, destination, id);
                });
              }
              return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  localizeCatalogText(l10n, item.title),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (item.subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    localizeCatalogText(l10n, item.subtitle!),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: tokens.muted),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (showEdit)
                      TextButton.icon(
                        onPressed: () {
                          final path = destination == AppDestination.progress
                              ? '/dashboard/$id/edit'
                              : '/attendance/$id/edit';
                          _openAndReload(context, path);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editLink),
                      ),
                    if (showExcuse)
                      TextButton.icon(
                        onPressed: () =>
                            _openAndReload(context, '/attendance/$id/excuse'),
                        icon: const Icon(Icons.note_alt_outlined),
                        label: Text(l10n.submitExcuseLink),
                      ),
                    if (destination == AppDestination.circles)
                      TextButton.icon(
                        onPressed: () =>
                            _openAndReload(context, '/messages/circle/$id'),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(l10n.openCircleChat),
                      ),
                    if (destination == AppDestination.circles &&
                        roleCanMutateStaff(role))
                      TextButton(
                        onPressed: () => _openAndReload(
                          context,
                          '/attendance/circle/$id',
                        ),
                        child: Text(l10n.viewAttendance),
                      ),
                    if (destination == AppDestination.circles &&
                        roleCanMutateStaff(role))
                      TextButton(
                        onPressed: () => _openAndReload(
                          context,
                          '/attendance/roster?circleId=$id',
                        ),
                        child: Text(l10n.takeCircleRoster),
                      ),
                    if (destination == AppDestination.circles &&
                        roleCanMutateCircles(role))
                      TextButton.icon(
                        onPressed: () =>
                            _openAndReload(context, '/circles/$id/edit'),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editLink),
                      ),
                    if (destination == AppDestination.payments && canAdmin)
                      TextButton.icon(
                        onPressed: () =>
                            _openAndReload(context, '/payments/$id/edit'),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editLink),
                      ),
                    if (_canEditPeople(destination, role))
                      TextButton.icon(
                        onPressed: () => _openAndReload(
                          context,
                          '${kNavDestinations.firstWhere((d) => d.id == destination).path}/$id/edit',
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editLink),
                      ),
                    if (destination == AppDestination.students &&
                        _canRegenerateParentInvite(role))
                      TextButton(
                        onPressed: () => _regenerateParentInvite(context, id),
                        child: Text(l10n.regenerateParentInvite),
                      ),
                    if (destination == AppDestination.enrollments &&
                        canAdmin &&
                        (item.fields['status'] ?? '').toUpperCase() ==
                            'PENDING') ...[
                      TextButton(
                        onPressed: () => _updateEnrollment(
                          context,
                          id,
                          'ACTIVE',
                        ),
                        child: Text(l10n.approve),
                      ),
                      TextButton(
                        onPressed: () => _updateEnrollment(
                          context,
                          id,
                          'REJECTED',
                        ),
                        child: Text(l10n.reject),
                      ),
                    ],
                    if (destination == AppDestination.students) ...[
                      TextButton(
                        onPressed: () =>
                            _openAndReload(context, '/goals/student/$id'),
                        child: Text(l10n.viewGoals),
                      ),
                      TextButton(
                        onPressed: () => _openAndReload(
                          context,
                          '/progress/student/$id',
                        ),
                        child: Text(l10n.viewProgress),
                      ),
                      TextButton(
                        onPressed: () => _openAndReload(
                          context,
                          '/attendance/student/$id',
                        ),
                        child: Text(l10n.viewAttendance),
                      ),
                      TextButton(
                        onPressed: () => _openAndReload(
                          context,
                          '/achievements/student/$id',
                        ),
                        child: Text(l10n.viewAchievements),
                      ),
                    ],
                    if (destination == AppDestination.progress)
                      TextButton(
                        onPressed: () {
                          final studentId = item.fields['studentId'] ??
                              context.read<SelectedChildCubit>().state;
                          if (studentId != null && studentId.isNotEmpty) {
                            _openAndReload(context, '/goals/student/$studentId');
                          }
                        },
                        child: Text(l10n.viewGoals),
                      ),
                    if (_canDelete(destination, role))
                      TextButton(
                        onPressed: () => _deleteRecord(context, destination, id),
                        child: Text(
                          destination == AppDestination.mosques
                              ? l10n.deactivateMosque
                              : l10n.deleteAction,
                        ),
                      ),
                  ],
                ),
                if (destination == AppDestination.mosques)
                  MosqueDeskActions(mosqueId: id),
                const SizedBox(height: 16),
                ...item.fields.entries
                    .where(
                      (entry) =>
                          !hideCatalogDetailField(entry.key, entry.value),
                    )
                    .map(
                  (entry) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(tokens.radius),
                      border: Border.all(color: tokens.surfaceBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            fieldLabel(l10n, entry.key),
                            style: TextStyle(color: tokens.muted),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(_fieldValue(l10n, entry.key, entry.value)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
            },
          );
        },
      ),
    );
  }

  Future<void> _markInboxRead(
    BuildContext context,
    AppDestination destination,
    String id,
  ) async {
    try {
      if (destination == AppDestination.notifications) {
        await getIt<MutationClient>().put('/api/v1/notifications/$id/read');
      } else if (destination == AppDestination.messages) {
        await getIt<MutationClient>().put('/api/v1/messages/$id/read');
      }
    } catch (e) {
      _markedInboxIds.remove('$destination-$id');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is Failure
                ? e.message
                : AppLocalizations.of(context).couldNotMarkRead,
          ),
        ),
      );
    }
  }

  String _fieldValue(AppLocalizations l10n, String key, String value) {
    if (key == 'method' || key == 'paymentMethod') {
      return paymentMethodLabel(l10n, value);
    }
    if (destination == AppDestination.achievements &&
        (key == 'type' || key == 'achievementType')) {
      return achievementTypeLabel(l10n, value);
    }
    return enumLabel(l10n, value);
  }

  Future<void> _openAndReload(BuildContext context, String path) async {
    await context.push(path);
    if (!context.mounted) return;
    context.read<ResourceDetailCubit>().load();
  }

  bool _canDelete(AppDestination destination, String role) {
    final normalized = normalizeRole(role);
    if (destination == AppDestination.mosques ||
        destination == AppDestination.mosqueAdmins) {
      return normalized == 'SUPER_ADMIN';
    }
    if (destination == AppDestination.parentStudents) {
      return normalized == 'SUPER_ADMIN';
    }
    return kCircleMutateRoles.contains(normalized) &&
        (destination == AppDestination.students ||
            destination == AppDestination.teachers);
  }

  bool _canEditPeople(AppDestination destination, String role) {
    final normalized = normalizeRole(role);
    if (destination == AppDestination.mosqueAdmins) {
      return normalized == 'SUPER_ADMIN';
    }
    return kCircleMutateRoles.contains(normalized) &&
        (destination == AppDestination.students ||
            destination == AppDestination.teachers ||
            destination == AppDestination.parentStudents);
  }

  bool _canRegenerateParentInvite(String role) {
    final normalized = normalizeRole(role);
    return normalized == 'SUPER_ADMIN' ||
        normalized == 'MOSQUE_ADMIN' ||
        normalized == 'TEACHER';
  }

  Future<void> _regenerateParentInvite(BuildContext context, String id) async {
    try {
      final result = await getIt<MutationClient>()
          .post('/api/v1/students/$id/parent-invite-code');
      if (!context.mounted) return;
      final code = result?['parentInviteCode'] ?? result?['inviteCode'] ?? result;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context).parentInviteCode}: $code')),
      );
      context.read<ResourceDetailCubit>().load();
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteRecord(
    BuildContext context,
    AppDestination destination,
    String id,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              destination == AppDestination.mosques
                  ? l10n.deactivateMosque
                  : l10n.deleteAction,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (destination == AppDestination.parentStudents ||
        destination == AppDestination.mosqueAdmins) {
      final ok = await ensureAuditReason(context);
      if (!ok || !context.mounted) return;
    }
    final path = switch (destination) {
      AppDestination.students => '/api/v1/students/$id',
      AppDestination.teachers => '/api/v1/teachers/$id',
      AppDestination.parentStudents => '/api/v1/parent-students/$id',
      AppDestination.mosqueAdmins => '/api/v1/mosque-admins/$id',
      AppDestination.mosques => '/api/v1/mosques/$id',
      _ => null,
    };
    if (path == null) return;
    try {
      await getIt<MutationClient>().delete(path);
      if (context.mounted && context.canPop()) context.pop();
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _updateEnrollment(
    BuildContext context,
    String id,
    String status,
  ) async {
    final ok = await ensureAuditReason(context);
    if (!ok || !context.mounted) return;
    try {
      await getIt<MutationClient>().put('/api/v1/enrollments/$id', {
        'status': status,
      });
      if (context.mounted) {
        context.read<ResourceDetailCubit>().load();
      }
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
