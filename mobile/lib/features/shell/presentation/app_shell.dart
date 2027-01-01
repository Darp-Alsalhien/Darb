import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).uri.path;
    final role = context.select<AuthSessionCubit, String>((cubit) {
      return cubit.state.mapOrNull(
            authenticated: (s) => s.session.role,
          ) ??
          '';
    });
    final primary = primaryTabsForRole(role);
    final tabs = <_TabSpec>[
      _TabSpec(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        path: '/home',
      ),
      for (final item in primary)
        _TabSpec(
          label: _label(item.labelKey, l10n),
          icon: item.icon,
          selectedIcon: _filled(item.icon),
          path: item.path,
        ),
      _TabSpec(
        label: l10n.navMore,
        icon: Icons.more_horiz,
        selectedIcon: Icons.more_horiz,
        path: '/more',
      ),
    ];

    var selected = tabs.indexWhere(
      (tab) => location == tab.path || location.startsWith('${tab.path}/'),
    );
    // A child's page belongs to the parent's home.
    if (selected < 0 && location.startsWith('/family/')) selected = 0;
    if (selected < 0) {
      selected = location == '/more' ? tabs.length - 1 : 0;
      // Highlight More when browsing a non-primary destination.
      final primaryPaths = {for (final p in primary) p.path, '/home'};
      if (!location.startsWith('/family/') &&
          !primaryPaths.any(
            (path) => location == path || location.startsWith('$path/'),
          )) {
        selected = tabs.length - 1;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: _DarbTabBar(
        tabs: tabs,
        selectedIndex: selected.clamp(0, tabs.length - 1),
        onSelect: (index) => context.go(tabs[index].path),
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
      'navMyPath' => l10n.navMyPath,
      _ => key,
    };
  }

  IconData _filled(IconData outlined) {
    return switch (outlined) {
      Icons.dashboard_outlined => Icons.dashboard,
      Icons.account_balance_outlined => Icons.account_balance,
      Icons.admin_panel_settings_outlined => Icons.admin_panel_settings,
      Icons.school_outlined => Icons.school,
      Icons.groups_outlined => Icons.groups,
      Icons.family_restroom_outlined => Icons.family_restroom,
      Icons.circle_outlined => Icons.circle,
      Icons.assignment_outlined => Icons.assignment,
      Icons.fact_check_outlined => Icons.fact_check,
      Icons.emoji_events_outlined => Icons.emoji_events,
      Icons.chat_bubble_outline => Icons.chat_bubble,
      Icons.notifications_outlined => Icons.notifications,
      Icons.payments_outlined => Icons.payments,
      Icons.description_outlined => Icons.description,
      Icons.menu_book_outlined => Icons.menu_book,
      Icons.person_outline => Icons.person,
      Icons.route_outlined => Icons.route,
      _ => outlined,
    };
  }
}

final class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;
}

class _DarbTabBar extends StatelessWidget {
  const _DarbTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<_TabSpec> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final duration = DarbMotion.of(context, DarbMotion.normal);
    return Material(
      color: tokens.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth / tabs.length;
              final textTheme = Theme.of(context).textTheme;
              final labelStyle = textTheme.labelSmall ?? const TextStyle();
              final baseSize = MediaQuery.textScalerOf(context)
                  .scale(labelStyle.fontSize ?? 12);
              final direction = Directionality.of(context);
              var widest = 0.0;
              for (final tab in tabs) {
                final painter = TextPainter(
                  text: TextSpan(
                    text: tab.label,
                    style: labelStyle.copyWith(
                      fontSize: baseSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  maxLines: 1,
                  textDirection: direction,
                  textScaler: TextScaler.noScaling,
                )..layout();
                if (painter.width > widest) widest = painter.width;
                painter.dispose();
              }
              final available = width - 6;
              // The bar has a fixed height; taller labels would overflow it.
              final labelFontSize = math.min(
                16.0,
                widest <= available || widest == 0
                    ? baseSize
                    : math.max(9.0, baseSize * available / widest),
              );
              final rtl = direction == TextDirection.rtl;
              final visualIndex = rtl
                  ? tabs.length - 1 - selectedIndex
                  : selectedIndex;
              const nuqtaWidth = 8.0;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: duration,
                    curve: DarbMotion.curve,
                    left: visualIndex * width + (width - nuqtaWidth) / 2,
                    top: 2,
                    child: const ExcludeSemantics(
                      child: Nuqta(size: 8),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        Expanded(
                          child: _TabButton(
                            spec: tabs[i],
                            selected: i == selectedIndex,
                            onTap: () => onSelect(i),
                            fontSize: labelFontSize,
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.spec,
    required this.selected,
    required this.onTap,
    required this.fontSize,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final color = selected ? tokens.lantern : tokens.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  selected ? spec.selectedIcon : spec.icon,
                  size: 24,
                  color: color,
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    spec.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      height: 1.2,
                      fontSize: fontSize,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
