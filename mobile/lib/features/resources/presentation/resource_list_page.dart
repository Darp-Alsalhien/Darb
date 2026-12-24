import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../workspace/presentation/mosque_context_cubit.dart';
import '../../workspace/presentation/selected_child_cubit.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../domain/repositories/resources_repository.dart';
import 'resource_list_cubit.dart';
import 'resource_list_state.dart';

class ResourceListPage extends StatelessWidget {
  const ResourceListPage({
    required this.destination,
    this.filterStudentId,
    this.filterCircleId,
    super.key,
  });

  final AppDestination destination;
  final String? filterStudentId;
  final String? filterCircleId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthSessionCubit, AuthSessionState>(
      builder: (context, authState) {
        final role = normalizeRole(
          authState.mapOrNull(authenticated: (s) => s.session.role) ?? '',
        );
        return BlocBuilder<WorkspaceCubit, WorkspaceState>(
          builder: (context, workspaceState) {
            final profile = workspaceState.mapOrNull(ready: (s) => s.profile);
            final selectedChild = context.watch<SelectedChildCubit>().state;
            final selectedMosque = context.watch<MosqueContextCubit>().state;
            final studentFilter = (filterStudentId != null &&
                    filterStudentId!.isNotEmpty)
                ? filterStudentId
                : selectedChild;
            if (destinationRequiresMosqueScope(
                  role: role,
                  destination: destination,
                ) &&
                (selectedMosque == null || selectedMosque.isEmpty)) {
              final tokens = AppThemeTokens.of(context);
              final l10n = AppLocalizations.of(context);
              return Scaffold(
                backgroundColor: tokens.sky,
                appBar: AppBar(
                  title: Text(_titleForDestination(destination, l10n)),
                  backgroundColor: tokens.sky,
                  foregroundColor: tokens.ink,
                ),
                body: Column(
                  children: [
                    _ListContextBar(destination: destination, role: role),
                    const Expanded(child: _MosqueWaitPane()),
                  ],
                ),
              );
            }
            return BlocProvider(
              key: ValueKey(
                '${destination.name}-${profile?.profileId}-$role-$studentFilter-$selectedMosque-$filterCircleId',
              ),
              create: (_) => ResourceListCubit(
                repository: getIt<ResourcesRepository>(),
                destination: destination,
                profile: profile,
                role: role,
                selectedStudentId: studentFilter,
                selectedMosqueId: selectedMosque,
                selectedCircleId: filterCircleId,
              )..load(),
              child: _ResourceListView(destination: destination),
            );
          },
        );
      },
    );
  }
}

class _ResourceListView extends StatelessWidget {
  const _ResourceListView({
    required this.destination,
  });

  final AppDestination destination;

  Future<void> _openAndReload(BuildContext context, String path) async {
    await context.push(path);
    if (!context.mounted) return;
    await context.read<ResourceListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final title = _titleFor(destination, l10n);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final createPath = createPathForDestination(destination);
    final showFab = createPath != null &&
        role.isNotEmpty &&
        roleCanMutateDestination(role, destination);

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
        actions: [
          if (destination == AppDestination.attendance &&
              roleCanMutateStaff(role))
            IconButton(
              tooltip: l10n.recordOneAttendance,
              onPressed: () => _openAndReload(context, '/attendance/new'),
              icon: const Icon(Icons.how_to_reg_outlined),
            ),
          if (destination == AppDestination.notifications &&
              kCircleMutateRoles.contains(normalizeRole(role)))
            IconButton(
              tooltip: l10n.sendNotificationTitle,
              onPressed: () => _openAndReload(context, '/notifications/new'),
              icon: const Icon(Icons.send_outlined),
            ),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: () => context.read<ResourceListCubit>().load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: showFab
          ? FloatingActionButton(
              tooltip: l10n.fabCreateTooltip,
              backgroundColor: tokens.lantern,
              foregroundColor: tokens.ink,
              onPressed: () => _openAndReload(context, createPath),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          _ListContextBar(destination: destination, role: role),
          Expanded(
            child: BlocBuilder<ResourceListCubit, ResourceListState>(
        builder: (context, state) {
          return state.when(
            loading: () => const Center(child: NuqtaLoader()),
            error: (message) => _MessagePane(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              body: message,
              actionLabel: l10n.retry,
              onAction: () => context.read<ResourceListCubit>().load(),
            ),
            ready: (items) {
              if (items.isEmpty) {
                return _MessagePane(
                  icon: Icons.inbox_outlined,
                  title: l10n.emptyList,
                  body: l10n.emptyListHint,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Material(
                    color: tokens.surface,
                    borderRadius: BorderRadius.circular(tokens.radius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(tokens.radius),
                      onTap: () {
                        if (destination == AppDestination.profile) {
                          return;
                        }
                        if (destination == AppDestination.messages) {
                          final circleId = item.fields['circleId'];
                          if (circleId != null && circleId.isNotEmpty) {
                            _openAndReload(
                              context,
                              '/messages/circle/$circleId',
                            );
                            return;
                          }
                        }
                        final base = kNavDestinations
                            .firstWhere((d) => d.id == destination)
                            .path;
                        _openAndReload(context, '$base/${item.id}');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(tokens.radius),
                          border: Border.all(color: tokens.surfaceBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizeCatalogText(l10n, item.title),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (item.subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                localizeCatalogText(l10n, item.subtitle!),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: tokens.muted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
            ),
          ),
        ],
      ),
    );
  }

  String _titleFor(AppDestination destination, AppLocalizations l10n) =>
      _titleForDestination(destination, l10n);
}

String _titleForDestination(AppDestination destination, AppLocalizations l10n) {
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
      AppDestination.home => l10n.navHome,
    };
}

class _ListContextBar extends StatefulWidget {
  const _ListContextBar({required this.destination, required this.role});

  final AppDestination destination;
  final String role;

  @override
  State<_ListContextBar> createState() => _ListContextBarState();
}

class _ListContextBarState extends State<_ListContextBar> {
  List<LookupOption> _children = const [];
  List<LookupOption> _mosques = const [];
  String? _mosqueError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      if (normalizeRole(widget.role) == 'PARENT') {
        final children = await getIt<LookupRepository>().myChildren();
        if (mounted) {
          setState(() => _children = children);
        }
      }
      if (normalizeRole(widget.role) == 'SUPER_ADMIN' &&
          (widget.destination == AppDestination.payments ||
              widget.destination == AppDestination.reports ||
              widget.destination == AppDestination.achievements ||
              widget.destination == AppDestination.students ||
              widget.destination == AppDestination.teachers ||
              widget.destination == AppDestination.enrollments ||
              widget.destination == AppDestination.circles ||
              widget.destination == AppDestination.attendance ||
              widget.destination == AppDestination.progress ||
              widget.destination == AppDestination.parentStudents ||
              widget.destination == AppDestination.mosqueAdmins)) {
        final mosques = await getIt<LookupRepository>().mosques();
        if (mounted) {
          setState(() => _mosques = mosques);
          if (mosques.isNotEmpty &&
              context.read<MosqueContextCubit>().state == null) {
            context.read<MosqueContextCubit>().select(mosques.first.id);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _mosqueError = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needsChild = normalizeRole(widget.role) == 'PARENT' &&
        (widget.destination == AppDestination.attendance ||
            widget.destination == AppDestination.achievements ||
            widget.destination == AppDestination.progress ||
            widget.destination == AppDestination.circles ||
            widget.destination == AppDestination.students);
    final needsMosque = normalizeRole(widget.role) == 'SUPER_ADMIN' &&
        (widget.destination == AppDestination.payments ||
            widget.destination == AppDestination.reports ||
            widget.destination == AppDestination.achievements ||
            widget.destination == AppDestination.students ||
            widget.destination == AppDestination.teachers ||
            widget.destination == AppDestination.enrollments ||
            widget.destination == AppDestination.circles ||
            widget.destination == AppDestination.attendance ||
            widget.destination == AppDestination.progress ||
            widget.destination == AppDestination.parentStudents ||
            widget.destination == AppDestination.mosqueAdmins);
    if (!needsChild && !needsMosque) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          if (needsChild && _children.isNotEmpty)
            DropdownButtonFormField<String>(
              key: ValueKey(context.watch<SelectedChildCubit>().state ?? ''),
              initialValue: context.watch<SelectedChildCubit>().state ?? '',
              decoration: InputDecoration(labelText: l10n.fieldChild),
              items: [
                DropdownMenuItem(value: '', child: Text(l10n.fieldAllChildren)),
                for (final child in _children)
                  DropdownMenuItem(value: child.id, child: Text(child.label)),
              ],
              onChanged: (id) {
                if (id == null || id.isEmpty) {
                  context.read<SelectedChildCubit>().selectAll();
                } else {
                  context.read<SelectedChildCubit>().select(id);
                }
              },
            ),
          if (needsMosque && _mosqueError != null)
            Text(_mosqueError!, style: TextStyle(color: AppThemeTokens.of(context).muted)),
          if (needsMosque && _mosques.isNotEmpty)
            DropdownButtonFormField<String>(
              key: ValueKey(
                context.watch<MosqueContextCubit>().state ?? _mosques.first.id,
              ),
              initialValue: context.watch<MosqueContextCubit>().state ??
                  _mosques.first.id,
              decoration: InputDecoration(labelText: l10n.fieldMosque),
              items: [
                for (final mosque in _mosques)
                  DropdownMenuItem(value: mosque.id, child: Text(mosque.label)),
              ],
              onChanged: (id) {
                if (id != null) context.read<MosqueContextCubit>().select(id);
              },
            ),
        ],
      ),
    );
  }
}

class _MessagePane extends StatelessWidget {
  const _MessagePane({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: tokens.lantern),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: tokens.muted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _MosqueWaitPane extends StatefulWidget {
  const _MosqueWaitPane();

  @override
  State<_MosqueWaitPane> createState() => _MosqueWaitPaneState();
}

class _MosqueWaitPaneState extends State<_MosqueWaitPane> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final mosques = await getIt<LookupRepository>().mosques();
      if (!mounted) return;
      if (mosques.isEmpty) {
        setState(() {
          _loading = false;
          _error = AppLocalizations.of(context).emptyList;
        });
        return;
      }
      if (context.read<MosqueContextCubit>().state == null) {
        context.read<MosqueContextCubit>().select(mosques.first.id);
      }
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Center(child: NuqtaLoader());
    }
    if (_error != null) {
      return _MessagePane(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        body: _error!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }
    return const Center(child: NuqtaLoader());
  }
}
