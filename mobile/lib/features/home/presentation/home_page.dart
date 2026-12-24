import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../auth/domain/entities/auth_session.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../auth/presentation/widgets/lantern_sky_background.dart';
import '../../workspace/domain/entities/workspace_profile.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: BlocBuilder<AuthSessionCubit, AuthSessionState>(
            builder: (context, authState) {
              final session = authState.mapOrNull(authenticated: (s) => s.session);
              final name = _displayName(context, session);
              final role = session?.role ?? '';
              final destinations = navForRole(role);

              return BlocBuilder<WorkspaceCubit, WorkspaceState>(
                builder: (context, workspaceState) {
                  final profile = workspaceState.mapOrNull(
                    ready: (s) => s.profile,
                  );
                  final mosqueName = profile?.mosqueName;
                  final needsJoin = _needsJoinMosque(profile, role);
                  final normalizedRole = normalizeRole(role);
                  final canLinkChild = normalizedRole == 'PARENT' &&
                      profile?.mosqueId != null &&
                      profile!.mosqueId!.isNotEmpty;
                  final goalsStudentIds = normalizedRole == 'STUDENT'
                      ? [
                          if (profile?.studentId != null &&
                              profile!.studentId!.isNotEmpty)
                            profile.studentId!,
                        ]
                      : normalizedRole == 'PARENT'
                          ? (profile?.parentStudentIds ?? const <String>[])
                          : const <String>[];

                  final workspaceError = workspaceState.mapOrNull(
                    error: (s) => s.message,
                  );
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    children: [
                      if (workspaceError != null) ...[
                        Text(
                          workspaceError,
                          style: TextStyle(color: tokens.lantern),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.read<WorkspaceCubit>().load(),
                          child: Text(l10n.retry),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.appTitle,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<AuthSessionCubit>().logout(),
                            child: Text(l10n.logoutButton),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(tokens.radius),
                          border: Border.all(color: tokens.surfaceBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.homeGreeting(name),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.homePathHint,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: tokens.muted),
                            ),
                            if (role.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.lantern.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _roleLabel(l10n, role),
                                  style: TextStyle(
                                    color: tokens.lantern,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            if (mosqueName != null && mosqueName.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                mosqueName,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: tokens.muted),
                              ),
                            ],
                            workspaceState.maybeWhen(
                              loading: () => const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: LinearProgressIndicator(),
                              ),
                              error: (message) => Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  message,
                                  style: TextStyle(color: tokens.muted),
                                ),
                              ),
                              orElse: () => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                      if (canLinkChild) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => context.push('/join'),
                          child: Text(l10n.linkAnotherChild),
                        ),
                      ],
                      if (goalsStudentIds.isNotEmpty)
                        _HomeGoalsButtons(
                          studentIds: goalsStudentIds,
                          parent: normalizedRole == 'PARENT',
                        ),
                      if (needsJoin) ...[
                        const SizedBox(height: 16),
                        Material(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(tokens.radius),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(tokens.radius),
                            onTap: () => context.push('/join'),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(tokens.radius),
                                border: Border.all(color: tokens.lantern),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.group_add_outlined,
                                      color: tokens.lantern),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.joinMosqueCta,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.joinMosqueCtaHint,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(color: tokens.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right,
                                      color: tokens.muted),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        l10n.homeShortcuts,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final item in destinations)
                            _ShortcutChip(
                              label: _label(item.labelKey, l10n),
                              icon: item.icon,
                              onTap: () => context.go(item.path),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _displayName(BuildContext context, AuthSession? session) {
    if (session == null || session.fullName.isEmpty) {
      return AppLocalizations.of(context).travelerName;
    }
    return session.fullName;
  }

  String _roleLabel(AppLocalizations l10n, String role) {
    return switch (normalizeRole(role)) {
      'STUDENT' => l10n.joinRoleStudent,
      'TEACHER' => l10n.joinRoleTeacher,
      'PARENT' => l10n.joinRoleParent,
      'MOSQUE_ADMIN' => l10n.roleMosqueAdmin,
      'SUPER_ADMIN' => l10n.roleSuperAdmin,
      _ => role,
    };
  }

  bool _needsJoinMosque(WorkspaceProfile? profile, String role) {
    if (!roleCanJoinViaInvite(role)) return false;
    if (profile == null) return false;
    final mosqueId = profile.mosqueId;
    if (mosqueId == null || mosqueId.isEmpty) return true;
    final status = profile.membershipStatus?.toUpperCase();
    return status == 'PENDING' || status == 'NONE';
  }

  String _label(String key, AppLocalizations l10n) {
    return switch (key) {
      'navAdmin' => l10n.navAdmin,
      'navMosques' => l10n.navMosques,
      'navMosqueAdmins' => l10n.navMosqueAdmins,
      'navTeachers' => l10n.navTeachers,
      'navStudents' => l10n.navStudents,
      'navParentStudents' => l10n.navParentStudents,
      'navCircles' => l10n.navCircles,
      'navEnrollments' => l10n.navEnrollments,
      'navAttendance' => l10n.navAttendance,
      'navAchievements' => l10n.navAchievements,
      'navMessages' => l10n.navMessages,
      'navNotifications' => l10n.navNotifications,
      'navPayments' => l10n.navPayments,
      'navReports' => l10n.navReports,
      'navProgress' => l10n.navProgress,
      'navProfile' => l10n.navProfile,
      _ => key,
    };
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Material(
      color: tokens.surface,
      borderRadius: BorderRadius.circular(tokens.radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius),
        child: Container(
          width: 150,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: tokens.surfaceBorder),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: tokens.lantern),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeGoalsButtons extends StatefulWidget {
  const _HomeGoalsButtons({
    required this.studentIds,
    required this.parent,
  });

  final List<String> studentIds;
  final bool parent;

  @override
  State<_HomeGoalsButtons> createState() => _HomeGoalsButtonsState();
}

class _HomeGoalsButtonsState extends State<_HomeGoalsButtons> {
  Map<String, String> _labels = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!widget.parent) return;
    try {
      final children = await getIt<LookupRepository>().myChildren();
      if (!mounted) return;
      setState(() {
        _labels = {
          for (final LookupOption child in children) child.id: child.label,
        };
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final studentId in widget.studentIds) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/goals/student/$studentId'),
            child: Text(
              widget.studentIds.length == 1
                  ? l10n.viewGoals
                  : '${l10n.viewGoals} · ${_labels[studentId] ?? studentId}',
            ),
          ),
        ],
      ],
    );
  }
}
