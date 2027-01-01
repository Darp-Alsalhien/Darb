import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final session = context.select<AuthSessionCubit, AuthSessionView>((cubit) {
      return cubit.state.mapOrNull(
            authenticated: (s) =>
                AuthSessionView(name: s.session.fullName, role: s.session.role),
          ) ??
          const AuthSessionView(name: '', role: '');
    });
    final items = navForRole(session.role);
    final name = session.name.isEmpty ? l10n.travelerName : session.name;

    final learning = _inGroup(items, _learning);
    final people = _inGroup(items, _people);
    final management = _inGroup(items, _management);
    final account = _inGroup(items, _account);

    return LanternPage(
      title: l10n.navMore,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          DarbSpace.xl,
        ),
        children: [
          DarbGroup(
            children: [
              DarbTile(
                leading: DarbAvatar(name: name, size: 48),
                title: name,
                subtitle: _roleLabel(l10n, session.role),
                chevron: true,
                onTap: () => context.go('/settings/profile'),
              ),
            ],
          ),
          if (learning.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbGroup(
              title: l10n.moreGroupLearning,
              children: [
                for (final item in learning) _destTile(context, item, l10n),
              ],
            ),
          ],
          if (people.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbGroup(
              title: l10n.moreGroupPeople,
              children: [
                for (final item in people) _destTile(context, item, l10n),
              ],
            ),
          ],
          if (management.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbGroup(
              title: l10n.moreGroupManagement,
              children: [
                for (final item in management) _destTile(context, item, l10n),
              ],
            ),
          ],
          const SizedBox(height: DarbSpace.lg),
          DarbGroup(
            title: l10n.moreGroupAccount,
            children: [
              for (final item in account) _destTile(context, item, l10n),
              DarbTile(
                leading: Icon(Icons.logout, color: tokens.danger),
                title: l10n.logoutButton,
                destructive: true,
                onTap: () => context.read<AuthSessionCubit>().logout(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  DarbTile _destTile(
    BuildContext context,
    NavDestination item,
    AppLocalizations l10n,
  ) {
    return DarbTile(
      leading: DarbIconBadge(icon: item.icon),
      title: _label(item.labelKey, l10n),
      chevron: true,
      onTap: () => context.go(item.path),
    );
  }

  List<NavDestination> _inGroup(
    List<NavDestination> items,
    Set<AppDestination> group,
  ) {
    return items
        .where((item) => group.contains(item.id))
        .toList(growable: false);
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

class AuthSessionView {
  const AuthSessionView({required this.name, required this.role});

  final String name;
  final String role;
}

const _learning = {
  AppDestination.journey,
  AppDestination.circles,
  AppDestination.attendance,
  AppDestination.progress,
  AppDestination.achievements,
  AppDestination.enrollments,
  AppDestination.messages,
};

const _people = {
  AppDestination.teachers,
  AppDestination.students,
  AppDestination.parentStudents,
  AppDestination.mosqueAdmins,
};

const _management = {
  AppDestination.admin,
  AppDestination.mosques,
  AppDestination.payments,
  AppDestination.reports,
  AppDestination.notifications,
};

const _account = {AppDestination.profile};
