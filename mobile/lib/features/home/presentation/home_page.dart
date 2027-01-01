import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_dashboard_page.dart';
import '../../family/presentation/parent_home.dart';
import '../../staff/presentation/teacher_home.dart';
import '../../journey/presentation/student_home_section.dart';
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

    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: BlocBuilder<AuthSessionCubit, AuthSessionState>(
            builder: (context, authState) {
              final session = authState.mapOrNull(
                authenticated: (s) => s.session,
              );
              final name = _displayName(context, session);
              final role = session?.role ?? '';
              final destinations = navForRole(role);
              final primary = primaryTabsForRole(role);

              return BlocBuilder<WorkspaceCubit, WorkspaceState>(
                builder: (context, workspaceState) {
                  final profile = workspaceState.mapOrNull(
                    ready: (s) => s.profile,
                  );
                  final mosqueName = profile?.mosqueName;
                  final needsJoin = _needsJoinMosque(profile, role);
                  final normalizedRole = normalizeRole(role);

                  final workspaceError = workspaceState.mapOrNull(
                    error: (s) => s.message,
                  );
                  final compact = _homeCompact(context);
                  if (normalizedRole == 'STUDENT') {
                    return _studentHome(
                      context,
                      name: name,
                      profile: profile,
                      loading: workspaceState is WorkspaceLoading,
                      error: workspaceError,
                      needsJoin: needsJoin,
                      destinations: destinations,
                      primary: primary,
                      compact: compact,
                    );
                  }
                  if (normalizedRole == 'PARENT') {
                    return _parentHome(
                      context,
                      name: name,
                      profile: profile,
                      error: workspaceError,
                      needsJoin: needsJoin,
                      destinations: destinations,
                      primary: primary,
                    );
                  }
                  final header = [
                    ..._greeting(context, name: name, mosqueName: mosqueName),
                    if (workspaceError != null) ...[
                      const SizedBox(height: DarbSpace.md),
                      _WorkspaceErrorCard(message: workspaceError),
                    ],
                    if (needsJoin) ...[
                      const SizedBox(height: DarbSpace.md),
                      const _JoinMosqueCard(),
                    ],
                  ];
                  if (normalizedRole != 'TEACHER') {
                    return AdminOverview(
                      key: ValueKey(profile?.profileId),
                      header: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: header,
                        ),
                      ],
                    );
                  }
                  // Without the profile no circle is known to be theirs.
                  if (profile == null) {
                    return ListView(
                      padding: const EdgeInsets.all(DarbSpace.pageGutter),
                      children: [
                        ...header,
                        if (workspaceState is WorkspaceLoading)
                          const Center(child: NuqtaLoader()),
                      ],
                    );
                  }
                  return TeacherHome(
                    teacherId: profile.teacherId,
                    header: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: header,
                      ),
                    ],
                    footer: [
                      DarbGroup(
                        title: l10n.homeAllAreas,
                        children: [
                          for (final item in destinations)
                            if (!primary.any((tab) => tab.id == item.id))
                              DarbTile(
                                leading: DarbIconBadge(icon: item.icon),
                                title: _label(item.labelKey, l10n),
                                chevron: true,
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

  /// The parent's home: the children first.
  Widget _parentHome(
    BuildContext context, {
    required String name,
    required WorkspaceProfile? profile,
    required String? error,
    required bool needsJoin,
    required List<NavDestination> destinations,
    required List<NavDestination> primary,
  }) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: DarbSpace.md);
    return ParentHome(
      header: [
        ..._greeting(context, name: name, mosqueName: profile?.mosqueName),
        if (error != null) ...[gap, _WorkspaceErrorCard(message: error)],
        if (needsJoin) ...[gap, const _JoinMosqueCard()],
      ],
      footer: [
        DarbGroup(
          title: l10n.homeAllAreas,
          children: [
            DarbTile(
              leading: const DarbIconBadge(
                icon: Icons.person_add_alt_1_outlined,
              ),
              title: l10n.linkAnotherChild,
              chevron: true,
              onTap: () => context.push('/join?role=PARENT'),
            ),
            for (final item in destinations)
              if (!primary.any((tab) => tab.id == item.id))
                DarbTile(
                  leading: DarbIconBadge(icon: item.icon),
                  title: _label(item.labelKey, l10n),
                  chevron: true,
                  onTap: () => context.go(item.path),
                ),
          ],
        ),
      ],
    );
  }

  List<Widget> _greeting(
    BuildContext context, {
    required String name,
    required String? mosqueName,
  }) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    return [
      Row(
        children: [
          const ExcludeSemantics(child: DarbMark(size: 36)),
          const Spacer(),
          _ProfileAvatarButton(name: name),
        ],
      ),
      const SizedBox(height: DarbSpace.xs),
      Text(l10n.homeGreetingLead, style: text.titleMedium),
      Semantics(header: true, child: Text(name, style: text.headlineSmall)),
      if (mosqueName != null && mosqueName.isNotEmpty)
        Text(mosqueName, style: text.bodyMedium?.copyWith(color: tokens.muted)),
    ];
  }

  /// The student's home: their path and next step first.
  Widget _studentHome(
    BuildContext context, {
    required String name,
    required WorkspaceProfile? profile,
    required bool loading,
    required String? error,
    required bool needsJoin,
    required List<NavDestination> destinations,
    required List<NavDestination> primary,
    required bool compact,
  }) {
    final l10n = AppLocalizations.of(context);
    final studentId = profile?.studentId;
    final mosqueName = profile?.mosqueName;
    final gap = SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg);
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        DarbSpace.pageGutter,
        compact ? DarbSpace.xs : DarbSpace.md,
        DarbSpace.pageGutter,
        DarbSpace.xl,
      ),
      children: [
        ..._greeting(context, name: name, mosqueName: mosqueName),
        if (error != null) ...[gap, _WorkspaceErrorCard(message: error)],
        if (needsJoin) ...[gap, const _JoinMosqueCard()],
        gap,
        if (studentId != null && studentId.isNotEmpty)
          StudentHomeSection(studentId: studentId)
        else if (loading)
          const Center(child: NuqtaLoader()),
        gap,
        DarbGroup(
          title: l10n.homeAllAreas,
          children: [
            if (studentId != null && studentId.isNotEmpty)
              DarbTile(
                leading: const DarbIconBadge(icon: Icons.flag_outlined),
                title: l10n.viewGoals,
                chevron: true,
                onTap: () => context.push('/goals/student/$studentId'),
              ),
            // The bottom tabs are not repeated here.
            for (final item in destinations)
              if (!primary.any((tab) => tab.id == item.id))
                DarbTile(
                  leading: DarbIconBadge(icon: item.icon),
                  title: _label(item.labelKey, l10n),
                  chevron: true,
                  onTap: () => context.go(item.path),
                ),
          ],
        ),
      ],
    );
  }

  String _displayName(BuildContext context, AuthSession? session) {
    if (session == null || session.fullName.isEmpty) {
      return AppLocalizations.of(context).travelerName;
    }
    return session.fullName;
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
      'navMyPath' => l10n.navMyPath,
      _ => key,
    };
  }
}

class _WorkspaceErrorCard extends StatelessWidget {
  const _WorkspaceErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: tokens.danger),
          ),
          const SizedBox(height: DarbSpace.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.read<WorkspaceCubit>().load(),
              child: Text(l10n.retry),
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinMosqueCard extends StatelessWidget {
  const _JoinMosqueCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    return DarbCard(
      onTap: () => context.push('/join'),
      padding: const EdgeInsets.all(DarbSpace.md),
      child: Row(
        children: [
          const DarbIconBadge(icon: Icons.group_add_outlined),
          const SizedBox(width: DarbSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.joinMosqueCta, style: text.titleSmall),
                const SizedBox(height: DarbSpace.xxs),
                Text(
                  l10n.joinMosqueCtaHint,
                  style: text.bodySmall?.copyWith(color: tokens.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tokens.muted),
        ],
      ),
    );
  }
}

bool _homeCompact(BuildContext context) {
  return MediaQuery.sizeOf(context).height < 640 ||
      MediaQuery.textScalerOf(context).scale(15) / 15 > 1.15;
}

class _ProfileAvatarButton extends StatelessWidget {
  const _ProfileAvatarButton({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.homeOpenProfile,
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.homeOpenProfile,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.go('/settings/profile'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(child: DarbAvatar(name: name, size: 40)),
          ),
        ),
      ),
    );
  }
}
