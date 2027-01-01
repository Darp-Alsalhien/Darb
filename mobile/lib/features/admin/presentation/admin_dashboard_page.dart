import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/network/audit_reason.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../core/ui/darb_text_metrics.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/invite_codes_card.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../family/domain/attention.dart';
import '../../family/presentation/family_cubit.dart';
import '../../family/presentation/family_widgets.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/presentation/admin_cubit.dart';
import '../../staff/presentation/staff_widgets.dart';
import '../../workspace/presentation/mosque_context_cubit.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => LanternPage(
    title: AppLocalizations.of(context).navAdmin,
    child: const AdminOverview(),
  );
}

/// The mosque's numbers, what needs a decision and how the circles do. The
/// home of a mosque admin and a super admin.
class AdminOverview extends StatefulWidget {
  const AdminOverview({this.header = const [], super.key});

  final List<Widget> header;

  @override
  State<AdminOverview> createState() => _AdminOverviewState();
}

class _AdminOverviewState extends State<AdminOverview> {
  List<LookupOption> _mosques = const [];
  bool _mosquesFailed = false;
  AdminCubit? _cubit;

  String get _role => normalizeRole(
    context.read<AuthSessionCubit>().state.mapOrNull(
          authenticated: (s) => s.session.role,
        ) ??
        '',
  );

  bool get _superAdmin => _role == 'SUPER_ADMIN';

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  Future<void> _start() async {
    if (_superAdmin) {
      try {
        final mosques = await getIt<LookupRepository>().mosques();
        if (!mounted) return;
        setState(() {
          _mosques = mosques;
          _mosquesFailed = false;
        });
        if (mosques.isNotEmpty &&
            context.read<MosqueContextCubit>().state == null) {
          context.read<MosqueContextCubit>().select(mosques.first.id);
        }
      } on Failure {
        if (!mounted) return;
        setState(() => _mosquesFailed = true);
      }
    }
    if (!mounted) return;
    _open();
  }

  /// A new cubit for the mosque now chosen.
  void _open() {
    _cubit?.close();
    final cubit = AdminCubit(
      StaffRepository(getIt<MutationClient>()),
      superAdmin: _superAdmin,
      mosqueId: currentMosqueId(context),
    );
    setState(() => _cubit = cubit);
    cubit.load();
  }

  Future<void> _refresh() async {
    if (_superAdmin && _mosques.isEmpty) return _start();
    await _cubit?.load();
  }

  void _failed(Failure failure) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure.message)));
  }

  Future<void> _review(String id, {required bool approve}) async {
    try {
      await _cubit!.reviewJoin(id, approve: approve);
    } on Failure catch (e) {
      _failed(e);
    }
  }

  Future<void> _decide(String id, {required bool approve}) async {
    final audit = await askAuditReason(context);
    if (audit == null || !mounted) return;
    try {
      await _cubit!.decideEnrollment(
        id,
        approve: approve,
        auditReason: audit.reason,
      );
    } on Failure catch (e) {
      _failed(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    final tokens = AppThemeTokens.of(context);
    return RefreshIndicator(
      color: tokens.lantern,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          DarbSpace.xl,
        ),
        child: cubit == null
            ? _column([
                ...widget.header,
                const Center(child: CircularProgressIndicator.adaptive()),
              ])
            : BlocBuilder<AdminCubit, AdminState>(
                bloc: cubit,
                builder: (context, state) => _column([
                  ...widget.header,
                  ..._sections(context, cubit, state),
                ]),
              ),
      ),
    );
  }

  Widget _column(List<Widget> sections) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, section) in sections.indexed) ...[
        if (i > 0) const SizedBox(height: DarbSpace.md),
        section,
      ],
    ],
  );

  List<Widget> _sections(
    BuildContext context,
    AdminCubit cubit,
    AdminState state,
  ) {
    final l10n = AppLocalizations.of(context);
    final muted = TextStyle(color: AppThemeTokens.of(context).muted);
    final pending = [
      for (final e in state.enrollments.data ?? const <StaffEnrollment>[])
        if (e.status == 'PENDING') e,
    ];
    final numbersFailed =
        state.students.failed ||
        state.circles.failed ||
        state.enrollments.failed ||
        state.overdue.failed;
    return [
      if (_mosquesFailed) RetryNote(onRetry: _start),
      if (_superAdmin && _mosques.isNotEmpty)
        MosqueScopePicker(
          options: _mosques,
          value: context.watch<MosqueContextCubit>().state ?? _mosques.first.id,
          onChanged: (_) => _open(),
        ),
      if (cubit.scoped) ...[
        DarbSectionHeader(title: l10n.adminOverview),
        _StatGrid(
          students: state.students.data,
          circles: state.circles.data?.length,
          pending: state.enrollments.data == null ? null : pending.length,
          overdue: state.overdue.data,
        ),
        if (numbersFailed)
          RetryNote(
            onRetry: () {
              cubit.loadStudents();
              cubit.loadOverdue();
              cubit.loadCircles();
            },
          ),
      ],
      _decisions(context, cubit, state, pending),
      if (cubit.scoped) ..._circles(context, cubit, state, muted),
      if (state.inviteCodes != null) InviteCodesCard(codes: state.inviteCodes),
      _shortcuts(context),
    ];
  }

  Widget _decisions(
    BuildContext context,
    AdminCubit cubit,
    AdminState state,
    List<StaffEnrollment> pending,
  ) {
    final l10n = AppLocalizations.of(context);
    final requests = state.requests;
    final items = requests.data;
    final nothing =
        items != null &&
        items.isEmpty &&
        pending.isEmpty &&
        (!cubit.scoped || state.enrollments.data != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarbSectionHeader(title: l10n.adminNeedsAttention),
        if (requests.failed) RetryNote(onRetry: cubit.loadRequests),
        if (items == null && !requests.failed)
          const Center(child: CircularProgressIndicator.adaptive()),
        if (nothing) Text(l10n.staffNothingToDecide),
        for (final item in items ?? const <Map<String, dynamic>>[]) ...[
          _DecisionCard(
            item: item,
            detail: _superAdmin
                ? item['mosqueName']?.toString()
                : l10n.staffJoinRequest,
            decide: !_superAdmin,
            onOpen: () {
              final mosqueId = item['mosqueId']?.toString();
              if (mosqueId != null && mosqueId.isNotEmpty) {
                context.push('/mosques/$mosqueId');
              }
            },
            onApprove: () => _review('${item['id']}', approve: true),
            onReject: () => _review('${item['id']}', approve: false),
          ),
          const SizedBox(height: DarbSpace.sm),
        ],
        for (final e in pending) ...[
          _DecisionCard(
            key: ValueKey('pending-${e.id}'),
            item: {'userFullName': e.studentName, 'status': 'PENDING'},
            detail: l10n.staffEnrollmentRequest(
              isolateName(context, e.circleName),
            ),
            decide: true,
            onOpen: () {},
            onApprove: () => _decide(e.id, approve: true),
            onReject: () => _decide(e.id, approve: false),
          ),
          const SizedBox(height: DarbSpace.sm),
        ],
      ],
    );
  }

  List<Widget> _circles(
    BuildContext context,
    AdminCubit cubit,
    AdminState state,
    TextStyle muted,
  ) {
    final l10n = AppLocalizations.of(context);
    final now = staffClock();
    final today = isoDay(now);
    final enrollments = state.enrollments.data?.where((e) => e.active);

    Future<void> take(StaffCircle circle) async {
      await context.push('/attendance/roster?circleId=${circle.id}');
      if (!cubit.isClosed) await cubit.load();
    }

    final active = state.circles.data?.where((c) => c.active);
    return [
      LoadablePanel<List<StaffCircle>>(
        title: l10n.staffToday,
        value: state.circles,
        onRetry: cubit.loadCircles,
        builder: (_) {
          final due = active!.where((c) => c.meetsOn(now) ?? true).toList();
          return [
            if (due.isEmpty) Text(l10n.staffNoneToday, style: muted),
            for (final circle in due)
              TodayCircleRow(
                circle: circle,
                primary: false,
                students: enrollments
                    ?.where((e) => e.circleId == circle.id)
                    .length,
                recorded: Loadable(
                  data: recordedOn(
                    today,
                    circle.id,
                    enrollments,
                    state.attendance[circle.id]?.data,
                  ),
                  failed: state.attendance[circle.id]?.failed ?? false,
                ),
                onTake: () => take(circle),
                onRetry: () => cubit.loadAttendance(circle.id),
              ),
          ];
        },
      ),
      if (active != null && active.isNotEmpty)
        JourneyPanel(
          title: l10n.staffCirclesWeek,
          children: [
            for (final circle in active)
              _CircleProgress(
                circle: circle,
                week: state.weeks[circle.id] ?? const Loadable(),
                onRetry: () => cubit.loadWeek(circle.id),
              ),
          ],
        ),
    ];
  }

  Widget _shortcuts(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    DarbTile tile(IconData icon, String title, VoidCallback onTap) => DarbTile(
      leading: DarbIconBadge(icon: icon),
      title: title,
      chevron: true,
      onTap: onTap,
    );
    final labels = {
      AppDestination.students: l10n.navStudents,
      AppDestination.teachers: l10n.navTeachers,
      AppDestination.circles: l10n.navCircles,
      AppDestination.enrollments: l10n.navEnrollments,
      AppDestination.parentStudents: l10n.navParentStudents,
      AppDestination.mosques: l10n.navMosques,
      AppDestination.mosqueAdmins: l10n.navMosqueAdmins,
      AppDestination.achievements: l10n.navAchievements,
      AppDestination.payments: l10n.navPayments,
      AppDestination.reports: l10n.navReports,
      AppDestination.notifications: l10n.navNotifications,
      AppDestination.progress: l10n.navProgress,
    };
    return DarbGroup(
      title: l10n.homeShortcuts,
      children: [
        tile(
          Icons.how_to_reg_outlined,
          l10n.homeTakeAttendance,
          () => context.push('/attendance/roster'),
        ),
        for (final item in navForRole(_role))
          if (labels[item.id] case final label?)
            tile(item.icon, label, () => context.go(item.path)),
      ],
    );
  }
}

class _CircleProgress extends StatelessWidget {
  const _CircleProgress({
    required this.circle,
    required this.week,
    required this.onRetry,
  });

  final StaffCircle circle;
  final Loadable<CircleWeek> week;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final data = week.data;
    return Padding(
      padding: const EdgeInsets.only(bottom: DarbSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(isolateName(context, circle.name), style: text.titleSmall),
          if (week.failed) RetryNote(onRetry: onRetry),
          if (data != null && data.target > 0) ...[
            const SizedBox(height: DarbSpace.xxs),
            JourneyBar(value: data.current / data.target),
            const SizedBox(height: DarbSpace.xxs),
            Text(
              l10n.journeyChallengeProgress(data.current, data.target),
              style: text.bodySmall,
            ),
          ] else if (data != null)
            Text(l10n.staffNoPoints, style: text.bodySmall),
        ],
      ),
    );
  }
}

/// The four numbers, two by two; one column only with large text. Each opens
/// the list behind it.
class _StatGrid extends StatelessWidget {
  const _StatGrid({
    required this.students,
    required this.circles,
    required this.pending,
    required this.overdue,
  });

  final int? students;
  final int? circles;
  final int? pending;
  final int? overdue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cells = [
      _StatCell(
        label: l10n.adminStatStudents,
        value: students,
        path: '/students',
      ),
      _StatCell(label: l10n.adminStatCircles, value: circles, path: '/circles'),
      _StatCell(
        label: l10n.adminStatPendingEnrollments,
        value: pending,
        path: '/enrollments',
        toneWhenPositive: StatusTone.warning,
      ),
      _StatCell(
        label: l10n.adminStatOverduePayments,
        value: overdue,
        path: '/payments',
        toneWhenPositive: StatusTone.danger,
      ),
    ];
    final columns = MediaQuery.textScalerOf(context).scale(15) / 15 > 1.15
        ? 1
        : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < cells.length; start += columns) ...[
          if (start > 0) const SizedBox(height: DarbSpace.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) const SizedBox(width: DarbSpace.sm),
                  Expanded(child: cells[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.path,
    this.toneWhenPositive,
  });

  final String label;
  final int? value;
  final String path;
  final StatusTone? toneWhenPositive;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    final toned = toneWhenPositive != null && (value ?? 0) > 0;
    final colors = toned ? toneColors(tokens, toneWhenPositive!) : null;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DarbCard(
          onTap: () => context.go(path),
          tone: DarbCardTone.sunken,
          padding: const EdgeInsets.all(DarbSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value == null ? '—' : '$value',
                      style: text.headlineMedium?.copyWith(
                        color: colors?.foreground ?? tokens.ink,
                        fontFeatures: const [FontFeature.liningFigures()],
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 20, color: tokens.muted),
                ],
              ),
              Text(
                label,
                style: text.bodySmall?.copyWith(
                  color: colors?.foreground ?? tokens.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.item,
    required this.decide,
    required this.onOpen,
    required this.onApprove,
    required this.onReject,
    this.detail,
    super.key,
  });

  final Map<String, dynamic> item;

  /// Approve and reject buttons; without them the card opens the record.
  final bool decide;

  /// What is being asked.
  final String? detail;
  final VoidCallback onOpen;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final title =
        '${item['summary'] ?? item['userFullName'] ?? item['mosqueName'] ?? ''}'
            .trim();
    final email = '${item['userEmail'] ?? ''}'.trim();
    final statusRaw = '${item['status'] ?? item['kind'] ?? ''}'.trim();
    final statusLabel = _localizeStatus(l10n, statusRaw);
    final summary = '${item['summary'] ?? ''}'.trim();
    final showStatusPill =
        statusLabel.isNotEmpty && (decide || summary.isEmpty);
    final card = DarbCard(
      onTap: decide ? null : onOpen,
      padding: const EdgeInsets.all(DarbSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.isEmpty ? l10n.emptyList : title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.xxs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                email,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: tokens.muted),
              ),
            ),
          ],
          if (detail != null) ...[
            const SizedBox(height: DarbSpace.xxs),
            Text(detail!, style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (showStatusPill) ...[
            const SizedBox(height: DarbSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(
                label: statusLabel,
                tone: toneForStatus(statusRaw),
              ),
            ),
          ],
          if (decide) ...[
            const SizedBox(height: DarbSpace.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final theme = Theme.of(context);
                final filledTheme = theme.filledButtonTheme.style;
                final outlinedTheme = theme.outlinedButtonTheme.style;
                final filledDefaults = const _FilledButtonDefaults()
                    .resolveDefault(context);
                final outlinedDefaults = const _OutlinedButtonDefaults()
                    .resolveDefault(context);
                final approveStyle = _buttonTextStyle(
                  theme,
                  filledTheme,
                  filledDefaults,
                );
                final rejectStyle = _buttonTextStyle(
                  theme,
                  outlinedTheme,
                  outlinedDefaults,
                );
                final approvePadding = _buttonPadding(
                  theme,
                  filledTheme,
                  filledDefaults,
                  Directionality.of(context),
                );
                final rejectPadding = _buttonPadding(
                  theme,
                  outlinedTheme,
                  outlinedDefaults,
                  Directionality.of(context),
                );
                final scaler = MediaQuery.textScalerOf(context);
                final direction = Directionality.of(context);
                final locale = Localizations.maybeLocaleOf(context);
                final half = (constraints.maxWidth - DarbSpace.sm) / 2;
                final approveFits =
                    darbLongestWordWidth(
                          text: l10n.approve,
                          style: approveStyle,
                          direction: direction,
                          textScaler: scaler,
                          locale: locale,
                        ) +
                        approvePadding <=
                    half + 1;
                final rejectFits =
                    darbLongestWordWidth(
                          text: l10n.reject,
                          style: rejectStyle,
                          direction: direction,
                          textScaler: scaler,
                          locale: locale,
                        ) +
                        rejectPadding <=
                    half + 1;
                final approve = FilledButton(
                  onPressed: onApprove,
                  child: Text(l10n.approve),
                );
                final reject = OutlinedButton(
                  onPressed: onReject,
                  child: Text(l10n.reject),
                );
                if (approveFits && rejectFits) {
                  return Row(
                    children: [
                      Expanded(child: approve),
                      const SizedBox(width: DarbSpace.sm),
                      Expanded(child: reject),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    approve,
                    const SizedBox(height: DarbSpace.sm),
                    reject,
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
    return card;
  }
}

TextStyle _buttonTextStyle(
  ThemeData theme,
  ButtonStyle? themeStyle,
  ButtonStyle defaultStyle,
) {
  final style = themeStyle?.textStyle ?? defaultStyle.textStyle;
  return style?.resolve(const <WidgetState>{}) ??
      theme.textTheme.labelLarge ??
      const TextStyle();
}

double _buttonPadding(
  ThemeData theme,
  ButtonStyle? themeStyle,
  ButtonStyle defaultStyle,
  TextDirection direction,
) {
  final padding =
      (themeStyle?.padding ?? defaultStyle.padding)
          ?.resolve(const <WidgetState>{})
          ?.resolve(direction) ??
      EdgeInsets.zero;
  final density =
      themeStyle?.visualDensity ??
      defaultStyle.visualDensity ??
      theme.visualDensity;
  final dx = density.baseSizeAdjustment.dx;
  return padding.horizontal + (dx > 0 ? dx * 2 : 0);
}

class _FilledButtonDefaults extends FilledButton {
  const _FilledButtonDefaults()
    : super(onPressed: null, child: const SizedBox.shrink());

  ButtonStyle resolveDefault(BuildContext context) => defaultStyleOf(context);
}

class _OutlinedButtonDefaults extends OutlinedButton {
  const _OutlinedButtonDefaults()
    : super(onPressed: null, child: const SizedBox.shrink());

  ButtonStyle resolveDefault(BuildContext context) => defaultStyleOf(context);
}

String _localizeStatus(AppLocalizations l10n, String raw) {
  if (raw.isEmpty) return '';
  return switch (raw.trim().toUpperCase()) {
    'PENDING_ENROLLMENT' => l10n.adminStuckPendingEnrollment,
    'PENDING_JOIN' => l10n.statusPending,
    _ => statusLabel(l10n, raw),
  };
}
