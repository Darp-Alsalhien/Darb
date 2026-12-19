import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final location = GoRouterState.of(context).uri.path;
    final role = context.select<AuthSessionCubit, String>((cubit) {
      return cubit.state.mapOrNull(
            authenticated: (s) => s.session.role,
          ) ??
          '';
    });
    final primary = primaryTabsForRole(role);
    final tabs = <_TabSpec>[
      _TabSpec(label: l10n.navHome, icon: Icons.home_outlined, path: '/home'),
      for (final item in primary)
        _TabSpec(
          label: _label(item.labelKey, l10n),
          icon: item.icon,
          path: item.path,
        ),
      _TabSpec(label: l10n.navMore, icon: Icons.more_horiz, path: '/more'),
    ];

    var selected = tabs.indexWhere(
      (tab) => location == tab.path || location.startsWith('${tab.path}/'),
    );
    if (selected < 0) {
      selected = location == '/more' ? tabs.length - 1 : 0;
      // Highlight More when browsing a non-primary destination.
      final primaryPaths = {for (final p in primary) p.path, '/home'};
      if (!primaryPaths.any(
        (path) => location == path || location.startsWith('$path/'),
      )) {
        selected = tabs.length - 1;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.lantern.withValues(alpha: 0.18),
        selectedIndex: selected.clamp(0, tabs.length - 1),
        onDestinationSelected: (index) => context.go(tabs[index].path),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.icon, color: tokens.lantern),
              label: tab.label,
            ),
        ],
      ),
    );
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

final class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final String path;
}
