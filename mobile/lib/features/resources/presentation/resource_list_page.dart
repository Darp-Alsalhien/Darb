import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_chrome.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../workspace/presentation/mosque_context_cubit.dart';
import '../../workspace/presentation/selected_child_cubit.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../domain/entities/catalog_item.dart';
import '../domain/repositories/resources_repository.dart';
import 'catalog_list_row.dart';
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
            final studentFilter =
                (filterStudentId != null && filterStudentId!.isNotEmpty)
                ? filterStudentId
                : selectedChild;
            if (destinationRequiresMosqueScope(
                  role: role,
                  destination: destination,
                ) &&
                (selectedMosque == null || selectedMosque.isEmpty)) {
              final l10n = AppLocalizations.of(context);
              return LanternPage(
                title: _titleForDestination(destination, l10n),
                child: Column(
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

class _ResourceListView extends StatefulWidget {
  const _ResourceListView({required this.destination});

  final AppDestination destination;

  @override
  State<_ResourceListView> createState() => _ResourceListViewState();
}

class _ResourceListViewState extends State<_ResourceListView> {
  final _search = TextEditingController();

  /// A status, `WAITING` for ungraded recitations, or null for everything.
  String? _filter;

  AppDestination get destination => widget.destination;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Lists staff look things up in.
  static const _searchable = {
    AppDestination.students,
    AppDestination.teachers,
    AppDestination.circles,
    AppDestination.enrollments,
    AppDestination.attendance,
    AppDestination.progress,
    AppDestination.achievements,
  };

  List<CatalogItem> _matching(List<CatalogItem> items) {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final item in items)
        if (_passes(item) &&
            (query.isEmpty ||
                [
                  item.title,
                  item.fields['studentName'],
                  item.fields['fullName'],
                  item.fields['circleName'],
                  item.fields['name'],
                ].any((v) => v?.toLowerCase().contains(query) ?? false)))
          item,
    ];
  }

  bool _passes(CatalogItem item) => switch (_filter) {
    null => true,
    'WAITING' =>
      item.fields['selfReported'] == 'true' && item.fields['verified'] != 'true',
    final status => (item.fields['status'] ?? '').toUpperCase() == status,
  };

  /// At the bottom of the page, where one hand reaches it.
  Widget _searchBar(AppLocalizations l10n) {
    final filters = <String, String>{
      if (destination == AppDestination.progress)
        'WAITING': l10n.waitingForGrade,
      if (destination == AppDestination.attendance) ...{
        'ABSENT': statusLabel(l10n, 'ABSENT'),
        'LATE': statusLabel(l10n, 'LATE'),
      },
      if (destination == AppDestination.enrollments)
        'PENDING': statusLabel(l10n, 'PENDING'),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (filters.isNotEmpty) ...[
          Wrap(
            spacing: DarbSpace.xs,
            children: [
              for (final entry in {null: l10n.staffFilterAll, ...filters}
                  .entries)
                ChoiceChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(entry.value),
                  selected: _filter == entry.key,
                  onSelected: (_) => setState(() => _filter = entry.key),
                ),
            ],
          ),
          const SizedBox(height: DarbSpace.xxs),
        ],
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.staffSearch,
            isDense: true,
            filled: true,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.staffClearSearch,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAndReload(BuildContext context, String path) async {
    await context.push(path);
    if (!context.mounted) return;
    await context.read<ResourceListCubit>().load();
  }

  Future<void> _reload(BuildContext context) {
    return context.read<ResourceListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final title = _titleFor(destination, l10n);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final userId = context.select<AuthSessionCubit, String?>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.userId),
    );
    final createPath = createPathForDestination(destination);
    // Students log their own recitations; they cannot edit anything else.
    final studentLog =
        destination == AppDestination.progress &&
        normalizeRole(role) == 'STUDENT';
    final showFab =
        createPath != null &&
        role.isNotEmpty &&
        (studentLog || roleCanMutateDestination(role, destination));

    final searching = _searchable.contains(destination) &&
        roleCanMutateStaff(role) &&
        context.select<ResourceListCubit, bool>(
          (c) => c.state.maybeWhen(
            ready: (items) => items.isNotEmpty,
            orElse: () => false,
          ),
        );
    return LanternPage(
      title: title,
      bottomBar: searching ? _searchBar(l10n) : null,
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
          onPressed: () => _reload(context),
          icon: const Icon(Icons.refresh),
        ),
      ],
      fab: showFab
          ? FloatingActionButton(
              tooltip: l10n.fabCreateTooltip,
              backgroundColor: tokens.lantern,
              foregroundColor: tokens.onLantern,
              onPressed: () => _openAndReload(context, createPath),
              child: const Icon(Icons.add),
            )
          : null,
      child: Column(
        children: [
          _ListContextBar(destination: destination, role: role),
          Expanded(
            child: BlocBuilder<ResourceListCubit, ResourceListState>(
              builder: (context, state) {
                return state.when(
                  loading: () => const Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      DarbSpace.pageGutter,
                      DarbSpace.md,
                      DarbSpace.pageGutter,
                      DarbSpace.md,
                    ),
                    child: DarbSkeletonList(rows: 6),
                  ),
                  error: (message) => RefreshIndicator(
                    color: tokens.lantern,
                    onRefresh: () => _reload(context),
                    child: _AlwaysScroll(
                      child: DarbMessagePane(
                        icon: Icons.error_outline,
                        title: l10n.loadFailed,
                        body: message,
                        actionLabel: l10n.retry,
                        onAction: () => _reload(context),
                      ),
                    ),
                  ),
                  ready: (items) {
                    if (items.isEmpty) {
                      return RefreshIndicator(
                        color: tokens.lantern,
                        onRefresh: () => _reload(context),
                        child: _AlwaysScroll(
                          child: DarbMessagePane(
                            icon: Icons.inbox_outlined,
                            title: l10n.emptyList,
                            body: l10n.emptyListHint,
                          ),
                        ),
                      );
                    }
                    final shown = searching ? _matching(items) : items;
                    return RefreshIndicator(
                      color: tokens.lantern,
                      onRefresh: () => _reload(context),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsetsDirectional.fromSTEB(
                          DarbSpace.pageGutter,
                          DarbSpace.sm,
                          DarbSpace.pageGutter,
                          (showFab ? 128.0 : 72.0) +
                              MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          if (shown.isEmpty) Text(l10n.staffNoMatch),
                          DarbEntrance(
                            child: DarbGroup(
                              children: [
                                for (final item in shown)
                                  CatalogListRow(
                                    destination: destination,
                                    item: item,
                                    currentUserId: userId,
                                    onTap: _tapFor(context, item),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  VoidCallback? _tapFor(BuildContext context, CatalogItem item) {
    if (destination == AppDestination.profile) return null;
    return () {
      if (destination == AppDestination.messages) {
        final circleId = item.fields['circleId'];
        if (circleId != null && circleId.isNotEmpty) {
          _openAndReload(context, '/messages/circle/$circleId');
          return;
        }
      }
      final base = kNavDestinations.firstWhere((d) => d.id == destination).path;
      _openAndReload(context, '$base/${item.id}');
    };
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
    AppDestination.journey => l10n.navMyPath,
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

  Future<void> _pickChild() async {
    final l10n = AppLocalizations.of(context);
    final selected = context.read<SelectedChildCubit>().state ?? '';
    final picked = await showDarbSheet<String>(
      context: context,
      title: l10n.fieldChild,
      builder: (sheetContext) {
        return DarbGroup(
          children: [
            DarbTile(
              title: l10n.fieldAllChildren,
              onTap: () => Navigator.of(sheetContext).pop(''),
              trailing: selected.isEmpty
                  ? Icon(
                      Icons.check,
                      color: AppThemeTokens.of(sheetContext).lantern,
                    )
                  : null,
            ),
            for (final child in _children)
              DarbTile(
                title: child.label,
                onTap: () => Navigator.of(sheetContext).pop(child.id),
                trailing: selected == child.id
                    ? Icon(
                        Icons.check,
                        color: AppThemeTokens.of(sheetContext).lantern,
                      )
                    : null,
              ),
          ],
        );
      },
    );
    if (picked == null || !mounted) return;
    if (picked.isEmpty) {
      context.read<SelectedChildCubit>().selectAll();
    } else {
      context.read<SelectedChildCubit>().select(picked);
    }
  }

  Future<void> _pickMosque() async {
    final l10n = AppLocalizations.of(context);
    final selected =
        context.read<MosqueContextCubit>().state ?? _mosques.first.id;
    final picked = await showDarbSheet<String>(
      context: context,
      title: l10n.fieldMosque,
      builder: (sheetContext) {
        return DarbGroup(
          children: [
            for (final mosque in _mosques)
              DarbTile(
                title: mosque.label,
                onTap: () => Navigator.of(sheetContext).pop(mosque.id),
                trailing: selected == mosque.id
                    ? Icon(
                        Icons.check,
                        color: AppThemeTokens.of(sheetContext).lantern,
                      )
                    : null,
              ),
          ],
        );
      },
    );
    if (picked == null || !mounted) return;
    context.read<MosqueContextCubit>().select(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needsChild =
        normalizeRole(widget.role) == 'PARENT' &&
        (widget.destination == AppDestination.attendance ||
            widget.destination == AppDestination.achievements ||
            widget.destination == AppDestination.progress ||
            widget.destination == AppDestination.circles ||
            widget.destination == AppDestination.students);
    final needsMosque =
        normalizeRole(widget.role) == 'SUPER_ADMIN' &&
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
    final selectedChild = context.watch<SelectedChildCubit>().state ?? '';
    String childLabel = l10n.fieldAllChildren;
    for (final child in _children) {
      if (child.id == selectedChild) {
        childLabel = child.label;
        break;
      }
    }
    final selectedMosque =
        context.watch<MosqueContextCubit>().state ??
        (_mosques.isEmpty ? '' : _mosques.first.id);
    String mosqueLabel = '';
    for (final mosque in _mosques) {
      if (mosque.id == selectedMosque) {
        mosqueLabel = mosque.label;
        break;
      }
    }
    return Column(
      children: [
        if (needsChild && _children.isNotEmpty)
          CatalogFilterBar(
            label: l10n.fieldChild,
            valueLabel: childLabel,
            onTap: _pickChild,
          ),
        if (needsMosque && _mosqueError != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              DarbSpace.pageGutter,
              DarbSpace.xs,
              DarbSpace.pageGutter,
              0,
            ),
            child: Text(
              _mosqueError!,
              style: TextStyle(color: AppThemeTokens.of(context).muted),
            ),
          ),
        if (needsMosque && _mosques.isNotEmpty)
          CatalogFilterBar(
            label: l10n.fieldMosque,
            valueLabel: mosqueLabel.isEmpty ? l10n.fieldMosque : mosqueLabel,
            onTap: _pickMosque,
          ),
      ],
    );
  }
}

class _AlwaysScroll extends StatelessWidget {
  const _AlwaysScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: true, child: child)],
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
      return Center(child: NuqtaLoader(semanticsLabel: l10n.loadingLabel));
    }
    if (_error != null) {
      return DarbMessagePane(
        icon: Icons.error_outline,
        title: l10n.loadFailed,
        body: _error!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }
    return Center(child: NuqtaLoader(semanticsLabel: l10n.loadingLabel));
  }
}
