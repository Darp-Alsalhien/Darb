import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../staff/presentation/student_sections.dart';
import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/audit_reason.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../mosques/presentation/mosque_desk_actions.dart';
import '../../workspace/presentation/selected_child_cubit.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../domain/entities/catalog_item.dart';
import '../domain/repositories/resources_repository.dart';
import 'catalog_detail_body.dart';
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
          child: _ResourceDetailView(destination: destination, id: id),
        );
      },
    );
  }
}

final _markedInboxIds = <String>{};

class _ResourceDetailView extends StatelessWidget {
  const _ResourceDetailView({required this.destination, required this.id});

  final AppDestination destination;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final showExcuse =
        destination == AppDestination.attendance && roleCanSubmitExcuse(role);
    final showEdit =
        roleCanMutateStaff(role) &&
        (destination == AppDestination.attendance ||
            destination == AppDestination.progress);
    final canAdmin = kCircleMutateRoles.contains(normalizeRole(role));

    return BlocBuilder<ResourceDetailCubit, ResourceDetailState>(
      builder: (context, state) {
        return state.when(
          loading: () => LanternPage(
            title: _detailTitle(destination, l10n),
            child: Center(
              child: NuqtaLoader(semanticsLabel: l10n.loadingLabel),
            ),
          ),
          error: (message) => LanternPage(
            title: _detailTitle(destination, l10n),
            child: DarbMessagePane(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              body: message,
              actionLabel: l10n.retry,
              onAction: () => context.read<ResourceDetailCubit>().load(),
            ),
          ),
          ready: (item) {
            // The server would turn any record into an excused absence.
            final canExcuse =
                showExcuse &&
                (item.fields['status'] ?? '').toUpperCase() == 'ABSENT';
            if (_markedInboxIds.add('$destination-$id')) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _markInboxRead(context, destination, id);
              });
            }
            return _DetailReady(
              destination: destination,
              id: id,
              item: item,
              role: role,
              showExcuse: canExcuse,
              showEdit: showEdit,
              canAdmin: canAdmin,
              host: this,
            );
          },
        );
      },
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

  String _fieldValue(
    BuildContext context,
    AppLocalizations l10n,
    String key,
    String value,
  ) {
    return catalogFieldValue(context, l10n, key, value);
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
      final result = await getIt<MutationClient>().post(
        '/api/v1/students/$id/parent-invite-code',
      );
      if (!context.mounted) return;
      final code =
          result?['parentInviteCode'] ?? result?['inviteCode'] ?? result;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context).parentInviteCode}: $code',
          ),
        ),
      );
      context.read<ResourceDetailCubit>().load();
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteRecord(
    BuildContext context,
    AppDestination destination,
    String id,
  ) async {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          destination == AppDestination.mosques
              ? l10n.deactivateMosqueTitle
              : l10n.deleteConfirmTitle,
        ),
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tokens.danger,
              foregroundColor: tokens.onLantern,
            ),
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
    var audit = const AuditAnswer();
    if (destination == AppDestination.parentStudents ||
        destination == AppDestination.mosqueAdmins) {
      final asked = await askAuditReason(context);
      if (asked == null || !context.mounted) return;
      audit = asked;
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
      await getIt<MutationClient>().delete(path, audit.reason);
      if (context.mounted && context.canPop()) context.pop();
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _updateEnrollment(
    BuildContext context,
    String id,
    String status,
  ) async {
    final audit = await askAuditReason(context);
    if (audit == null || !context.mounted) return;
    try {
      await getIt<MutationClient>().put('/api/v1/enrollments/$id', {
        'status': status,
      }, audit.reason);
      if (context.mounted) {
        context.read<ResourceDetailCubit>().load();
      }
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _DetailReady extends StatelessWidget {
  const _DetailReady({
    required this.destination,
    required this.id,
    required this.item,
    required this.role,
    required this.showExcuse,
    required this.showEdit,
    required this.canAdmin,
    required this.host,
  });

  final AppDestination destination;
  final String id;
  final CatalogItem item;
  final String role;
  final bool showExcuse;
  final bool showEdit;
  final bool canAdmin;
  final _ResourceDetailView host;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pendingEnrollment =
        destination == AppDestination.enrollments &&
        canAdmin &&
        (item.fields['status'] ?? '').toUpperCase() == 'PENDING';
    final circleStaff =
        destination == AppDestination.circles && roleCanMutateStaff(role);
    final parentExcuse = showExcuse && normalizeRole(role) == 'PARENT';

    Widget? primary;
    if (pendingEnrollment) {
      primary = CatalogPrimaryBar(
        primaryLabel: l10n.approve,
        onPrimary: () => host._updateEnrollment(context, id, 'ACTIVE'),
        secondaryLabel: l10n.reject,
        onSecondary: () => host._updateEnrollment(context, id, 'REJECTED'),
      );
    } else if (circleStaff) {
      primary = CatalogPrimaryBar(
        primaryLabel: l10n.takeCircleRoster,
        onPrimary: () =>
            host._openAndReload(context, '/attendance/roster?circleId=$id'),
      );
    } else if (destination == AppDestination.circles) {
      primary = CatalogPrimaryBar(
        primaryLabel: l10n.openCircleChat,
        onPrimary: () => host._openAndReload(context, '/messages/circle/$id'),
      );
    } else if (destination == AppDestination.payments && canAdmin) {
      primary = CatalogPrimaryBar(
        primaryLabel: l10n.editLink,
        onPrimary: () => host._openAndReload(context, '/payments/$id/edit'),
      );
    } else if (parentExcuse) {
      primary = CatalogPrimaryBar(
        primaryLabel: l10n.submitExcuseLink,
        onPrimary: () => host._openAndReload(context, '/attendance/$id/excuse'),
      );
    }

    final actions = <CatalogActionTile>[
      if (showEdit)
        CatalogActionTile(
          icon: Icons.edit_outlined,
          label: l10n.editLink,
          onTap: () {
            final path = destination == AppDestination.progress
                ? '/dashboard/$id/edit'
                : '/attendance/$id/edit';
            host._openAndReload(context, path);
          },
        ),
      if (showExcuse && primary == null)
        CatalogActionTile(
          icon: Icons.note_alt_outlined,
          label: l10n.submitExcuseLink,
          onTap: () => host._openAndReload(context, '/attendance/$id/excuse'),
        ),
      if (destination == AppDestination.circles && circleStaff)
        CatalogActionTile(
          icon: Icons.chat_bubble_outline,
          label: l10n.openCircleChat,
          onTap: () => host._openAndReload(context, '/messages/circle/$id'),
        ),
      if (destination == AppDestination.circles && roleCanMutateStaff(role))
        CatalogActionTile(
          icon: Icons.event_available_outlined,
          label: l10n.viewAttendance,
          onTap: () => host._openAndReload(context, '/attendance/circle/$id'),
        ),
      if (destination == AppDestination.circles && roleCanMutateCircles(role))
        CatalogActionTile(
          icon: Icons.edit_outlined,
          label: l10n.editLink,
          onTap: () => host._openAndReload(context, '/circles/$id/edit'),
        ),
      if (host._canEditPeople(destination, role))
        CatalogActionTile(
          icon: Icons.edit_outlined,
          label: l10n.editLink,
          onTap: () => host._openAndReload(
            context,
            '${kNavDestinations.firstWhere((d) => d.id == destination).path}/$id/edit',
          ),
        ),
      if (destination == AppDestination.students &&
          host._canRegenerateParentInvite(role))
        CatalogActionTile(
          icon: Icons.vpn_key_outlined,
          label: l10n.regenerateParentInvite,
          onTap: () => host._regenerateParentInvite(context, id),
        ),
      if (destination == AppDestination.students) ...[
        CatalogActionTile(
          icon: Icons.flag_outlined,
          label: l10n.viewGoals,
          onTap: () => host._openAndReload(context, '/goals/student/$id'),
        ),
        CatalogActionTile(
          icon: Icons.menu_book_outlined,
          label: l10n.viewProgress,
          onTap: () => host._openAndReload(context, '/progress/student/$id'),
        ),
        CatalogActionTile(
          icon: Icons.event_available_outlined,
          label: l10n.viewAttendance,
          onTap: () => host._openAndReload(context, '/attendance/student/$id'),
        ),
        CatalogActionTile(
          icon: Icons.workspace_premium_outlined,
          label: l10n.viewAchievements,
          onTap: () =>
              host._openAndReload(context, '/achievements/student/$id'),
        ),
      ],
      if (destination == AppDestination.progress)
        CatalogActionTile(
          icon: Icons.flag_outlined,
          label: l10n.viewGoals,
          onTap: () {
            final studentId =
                item.fields['studentId'] ??
                context.read<SelectedChildCubit>().state;
            if (studentId != null && studentId.isNotEmpty) {
              host._openAndReload(context, '/goals/student/$studentId');
            }
          },
        ),
    ];

    final scale = MediaQuery.textScalerOf(context).scale(1);
    final stackedPrimary =
        pendingEnrollment &&
        catalogPrimaryBarStacks(
          context,
          primaryLabel: l10n.approve,
          secondaryLabel: l10n.reject,
        );
    final barReserve = primary == null
        ? 0.0
        : stackedPrimary
        ? 132.0
        : 68.0;

    return LanternPage(
      title: _detailTitle(destination, l10n),
      bottomBar: primary,
      child: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          32 * scale + barReserve + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          CatalogDetailIdentity(destination: destination, item: item),
          if (destination == AppDestination.students &&
              roleCanMutateStaff(role)) ...[
            const SizedBox(height: DarbSpace.lg),
            StaffStudentSections(
              key: ValueKey('student-$id'),
              studentId: id,
              mosqueId: item.fields['mosqueId'],
              canAward: roleCanAwardAchievements(role),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbGroup(
              title: l10n.sectionActions,
              children: [
                for (final action in actions)
                  DarbTile(
                    leading: DarbIconBadge(icon: action.icon),
                    title: action.label,
                    onTap: action.onTap,
                    chevron: true,
                  ),
              ],
            ),
          ],
          if (destination == AppDestination.mosques) ...[
            const SizedBox(height: DarbSpace.lg),
            MosqueDeskActions(mosqueId: id),
          ],
          const SizedBox(height: DarbSpace.lg),
          CatalogFactGroup(
            destination: destination,
            item: item,
            valueOf: host._fieldValue,
          ),
          if (host._canDelete(destination, role)) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbGroup(
              children: [
                DarbTile(
                  leading: const Icon(Icons.delete_outline),
                  title: destination == AppDestination.mosques
                      ? l10n.deactivateMosque
                      : l10n.deleteAction,
                  destructive: true,
                  onTap: () => host._deleteRecord(context, destination, id),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _detailTitle(AppDestination destination, AppLocalizations l10n) {
  return switch (destination) {
    AppDestination.admin => l10n.navAdmin,
    AppDestination.mosques => l10n.navMosques,
    AppDestination.mosqueAdmins => l10n.navMosqueAdmins,
    AppDestination.teachers => l10n.navTeachers,
    AppDestination.students => l10n.navStudents,
    AppDestination.parentStudents => l10n.navParentStudents,
    AppDestination.circles => l10n.navCircles,
    AppDestination.enrollments => l10n.navEnrollments,
    AppDestination.attendance => l10n.navAttendance,
    AppDestination.achievements => l10n.navAchievements,
    AppDestination.messages => l10n.navMessages,
    AppDestination.notifications => l10n.navNotifications,
    AppDestination.payments => l10n.navPayments,
    AppDestination.reports => l10n.navReports,
    AppDestination.progress => l10n.navProgress,
    AppDestination.profile => l10n.navProfile,
    AppDestination.home => l10n.detailsTitle,
    AppDestination.journey => l10n.navMyPath,
  };
}
