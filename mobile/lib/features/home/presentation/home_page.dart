import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_chrome.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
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
              final session = authState.mapOrNull(
                authenticated: (s) => s.session,
              );
              final name = _displayName(context, session);
              final role = session?.role ?? '';
              final destinations = navForRole(role);
              final primary = primaryTabsForRole(role);
              final create = _primaryCreate(role, destinations);
              final covered = <AppDestination>{
                if (create != null) create.$1,
                for (final item in primary) item.id,
              };
              final remaining = destinations
                  .where((item) => !covered.contains(item.id))
                  .toList(growable: false);

              return BlocBuilder<WorkspaceCubit, WorkspaceState>(
                builder: (context, workspaceState) {
                  final profile = workspaceState.mapOrNull(
                    ready: (s) => s.profile,
                  );
                  final mosqueName = profile?.mosqueName;
                  final needsJoin = _needsJoinMosque(profile, role);
                  final normalizedRole = normalizeRole(role);
                  final canLinkChild =
                      normalizedRole == 'PARENT' &&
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
                  final compact = _homeCompact(context);
                  final tileItems = [
                    for (final item in primary)
                      if (create == null || item.id != create.$1) item,
                  ];

                  return ListView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      DarbSpace.pageGutter,
                      compact ? DarbSpace.xs : DarbSpace.md,
                      DarbSpace.pageGutter,
                      DarbSpace.xl,
                    ),
                    children: [
                      DarbEntrance(
                        child: Row(
                          children: [
                            const ExcludeSemantics(child: DarbMark(size: 36)),
                            const Spacer(),
                            _ProfileAvatarButton(name: name),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? DarbSpace.xs : DarbSpace.md),
                      DarbEntrance(
                        index: 1,
                        child: _HomeHero(
                          name: name,
                          mosqueName: mosqueName,
                          roleLabel: role.isEmpty
                              ? null
                              : _roleLabel(l10n, role),
                          pathHint: l10n.homePathHint,
                          compact: compact,
                          loading: workspaceState.maybeWhen(
                            loading: () => true,
                            orElse: () => false,
                          ),
                        ),
                      ),
                      if (workspaceError != null) ...[
                        const SizedBox(height: DarbSpace.md),
                        DarbCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                workspaceError,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: tokens.danger),
                              ),
                              const SizedBox(height: DarbSpace.sm),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  onPressed: () =>
                                      context.read<WorkspaceCubit>().load(),
                                  child: Text(l10n.retry),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (create != null) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        DarbEntrance(
                          index: 2,
                          child: _HomePrimaryAction(
                            label: _createLabel(create.$1, l10n),
                            onPressed: () => context.push(create.$2),
                          ),
                        ),
                      ],
                      if (normalizedRole == 'PARENT' &&
                          goalsStudentIds.isNotEmpty) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        _HomeGoalsButtons(
                          studentIds: goalsStudentIds,
                          parent: true,
                          selfName: name,
                        ),
                      ],
                      if (tileItems.isNotEmpty) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        DarbEntrance(
                          index: 3,
                          child: _PrimaryDestinations(
                            items: tileItems,
                            featuredFirst: create == null,
                            labelOf: (item) => _label(item.labelKey, l10n),
                          ),
                        ),
                      ],
                      if (normalizedRole == 'STUDENT' &&
                          goalsStudentIds.isNotEmpty) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        _HomeGoalsButtons(
                          studentIds: goalsStudentIds,
                          parent: false,
                          selfName: name,
                        ),
                      ],
                      if (canLinkChild) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        DarbGroup(
                          children: [
                            DarbTile(
                              leading: const DarbIconBadge(
                                icon: Icons.person_add_alt_1_outlined,
                              ),
                              title: l10n.linkAnotherChild,
                              chevron: true,
                              onTap: () => context.push('/join'),
                            ),
                          ],
                        ),
                      ],
                      if (needsJoin) ...[
                        const SizedBox(height: DarbSpace.lg),
                        DarbCard(
                          onTap: () => context.push('/join'),
                          padding: const EdgeInsets.all(DarbSpace.md),
                          child: Row(
                            children: [
                              const DarbIconBadge(
                                icon: Icons.group_add_outlined,
                              ),
                              const SizedBox(width: DarbSpace.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.joinMosqueCta,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: DarbSpace.xxs),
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
                              Icon(Icons.chevron_right, color: tokens.muted),
                            ],
                          ),
                        ),
                      ],
                      if (remaining.isNotEmpty) ...[
                        SizedBox(height: compact ? DarbSpace.md : DarbSpace.lg),
                        DarbGroup(
                          title: l10n.homeAllAreas,
                          children: [
                            for (final item in remaining)
                              DarbTile(
                                leading: DarbIconBadge(icon: item.icon),
                                title: _label(item.labelKey, l10n),
                                chevron: true,
                                onTap: () => context.go(item.path),
                              ),
                          ],
                        ),
                      ],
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

  (AppDestination, String)? _primaryCreate(
    String role,
    List<NavDestination> destinations,
  ) {
    const order = <AppDestination>[
      AppDestination.attendance,
      AppDestination.progress,
      AppDestination.circles,
      AppDestination.enrollments,
      AppDestination.payments,
      AppDestination.students,
      AppDestination.teachers,
      AppDestination.reports,
      AppDestination.achievements,
    ];
    for (final id in order) {
      if (!roleCanMutateDestination(role, id)) continue;
      final path = createPathForDestination(id);
      if (path == null) continue;
      if (!destinations.any((item) => item.id == id)) continue;
      return (id, path);
    }
    return null;
  }

  String _createLabel(AppDestination destination, AppLocalizations l10n) {
    return switch (destination) {
      AppDestination.attendance => l10n.homeTakeAttendance,
      AppDestination.progress => l10n.createMemorizationTitle,
      AppDestination.circles => l10n.createCircleTitle,
      AppDestination.enrollments => l10n.createEnrollmentTitle,
      AppDestination.payments => l10n.createPaymentTitle,
      AppDestination.students => l10n.createStudentTitle,
      AppDestination.teachers => l10n.createTeacherTitle,
      AppDestination.reports => l10n.navReports,
      AppDestination.achievements => l10n.navAchievements,
      _ => l10n.homeShortcuts,
    };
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

bool _homeCompact(BuildContext context) {
  return MediaQuery.sizeOf(context).height < 640 ||
      MediaQuery.textScalerOf(context).scale(15) / 15 > 1.15;
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.name,
    required this.mosqueName,
    required this.roleLabel,
    required this.pathHint,
    required this.compact,
    required this.loading,
  });

  final String name;
  final String? mosqueName;
  final String? roleLabel;
  final String pathHint;
  final bool compact;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    // The hero path enters near 20% of the card height and climbs to its
    // crest above the greeting. Reserve a compact band at the text scale so
    // the gold stroke never crosses the greeting text.
    final pathBand = 44.0 * scale.clamp(1.0, 1.3);
    final showMosque = mosqueName != null && mosqueName!.isNotEmpty;
    final showRole = roleLabel != null && roleLabel!.isNotEmpty;
    final showHint = !compact;

    return DarbCard(
      tone: DarbCardTone.hero,
      padding: EdgeInsetsDirectional.fromSTEB(
        DarbSpace.lg,
        compact ? DarbSpace.sm : DarbSpace.md,
        DarbSpace.lg,
        compact ? DarbSpace.sm : DarbSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: pathBand),
          Text(
            l10n.homeGreetingLead,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: tokens.onHero),
          ),
          const SizedBox(height: DarbSpace.xxs),
          Semantics(
            header: true,
            child: Text(
              name,
              style:
                  (compact
                          ? Theme.of(context).textTheme.headlineSmall
                          : Theme.of(context).textTheme.headlineMedium)
                      ?.copyWith(color: tokens.onHero),
            ),
          ),
          if (showMosque || showRole) ...[
            const SizedBox(height: DarbSpace.xs),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showMosque)
                  Text(
                    mosqueName!,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.onHero.withValues(alpha: 0.82),
                    ),
                  ),
                if (showMosque && showRole)
                  const SizedBox(height: DarbSpace.xxs),
                if (showRole)
                  Text(
                    roleLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.onHero.withValues(alpha: 0.82),
                    ),
                  ),
              ],
            ),
          ],
          if (showHint) ...[
            const SizedBox(height: DarbSpace.xs),
            Text(
              pathHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: tokens.heroGold.withValues(alpha: 0.92)),
            ),
          ],
          if (loading)
            const Padding(
              padding: EdgeInsets.only(top: DarbSpace.sm),
              child: NuqtaLoader(),
            ),
        ],
      ),
    );
  }
}

class _HomePrimaryAction extends StatelessWidget {
  const _HomePrimaryAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: LanternSubmitButton(label: label, onPressed: onPressed),
    );
  }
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

class _PrimaryDestinations extends StatelessWidget {
  const _PrimaryDestinations({
    required this.items,
    required this.labelOf,
    required this.featuredFirst,
  });

  final List<NavDestination> items;
  final String Function(NavDestination item) labelOf;
  final bool featuredFirst;

  @override
  Widget build(BuildContext context) {
    if (!featuredFirst) {
      return _PrimaryTileFlow(items: items, labelOf: labelOf);
    }

    final first = items.first;
    final rest = items.skip(1).toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PrimaryTile(
          item: first,
          label: labelOf(first),
          featured: true,
          chevron: true,
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: DarbSpace.sm),
          _PrimaryTileFlow(items: rest, labelOf: labelOf),
        ],
      ],
    );
  }
}

class _PrimaryTileFlow extends StatelessWidget {
  const _PrimaryTileFlow({required this.items, required this.labelOf});

  final List<NavDestination> items;
  final String Function(NavDestination item) labelOf;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
        final stack =
            constraints.maxWidth < 340 ||
            scale > 1.15 ||
            !_wordsFit(context, constraints.maxWidth, items, labelOf);
        if (stack || items.length == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: DarbSpace.sm),
                _PrimaryTile(
                  item: items[i],
                  label: labelOf(items[i]),
                  featured: false,
                  chevron: true,
                ),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: DarbSpace.sm),
                Expanded(
                  child: _PrimaryTile(
                    item: items[i],
                    label: labelOf(items[i]),
                    featured: false,
                    chevron: false,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  bool _wordsFit(
    BuildContext context,
    double maxWidth,
    List<NavDestination> items,
    String Function(NavDestination item) labelOf,
  ) {
    final count = items.length;
    final room =
        (maxWidth - DarbSpace.sm * (count - 1)) / count -
        2 * DarbSpace.md -
        36 -
        DarbSpace.sm;
    if (room <= 0) return false;
    final style = Theme.of(context).textTheme.titleSmall;
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    for (final item in items) {
      for (final word in labelOf(item).split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          maxLines: 1,
          textDirection: direction,
          textScaler: textScaler,
        )..layout();
        final width = painter.width;
        painter.dispose();
        if (width > room) return false;
      }
    }
    return true;
  }
}

class _PrimaryTile extends StatelessWidget {
  const _PrimaryTile({
    required this.item,
    required this.label,
    required this.featured,
    required this.chevron,
  });

  final NavDestination item;
  final String label;
  final bool featured;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return DarbCard(
      onTap: () => context.go(item.path),
      padding: EdgeInsetsDirectional.fromSTEB(
        DarbSpace.md,
        featured ? DarbSpace.md : DarbSpace.sm,
        DarbSpace.md,
        featured ? DarbSpace.md : DarbSpace.sm,
      ),
      child: featured
          ? Row(
              children: [
                DarbIconBadge(icon: item.icon),
                const SizedBox(width: DarbSpace.md),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (chevron) Icon(Icons.chevron_right, color: tokens.muted),
              ],
            )
          : Row(
              children: [
                DarbIconBadge(icon: item.icon),
                const SizedBox(width: DarbSpace.sm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (chevron)
                  Icon(Icons.chevron_right, color: tokens.muted, size: 20),
              ],
            ),
    );
  }
}

class _HomeGoalsButtons extends StatefulWidget {
  const _HomeGoalsButtons({
    required this.studentIds,
    required this.parent,
    required this.selfName,
  });

  final List<String> studentIds;
  final bool parent;
  final String selfName;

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DarbGroup(
      title: widget.parent && widget.studentIds.length > 1
          ? l10n.viewGoals
          : null,
      children: [
        for (final studentId in widget.studentIds)
          DarbTile(
            leading: DarbAvatar(
              name: widget.parent
                  ? (_labels[studentId] ?? l10n.travelerName)
                  : widget.selfName,
              size: 36,
            ),
            title: widget.parent
                ? (_labels[studentId] ?? l10n.travelerName)
                : l10n.viewGoals,
            subtitle: widget.parent ? l10n.viewGoals : widget.selfName,
            chevron: true,
            onTap: () => context.push('/goals/student/$studentId'),
          ),
      ],
    );
  }
}
