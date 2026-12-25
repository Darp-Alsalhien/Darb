import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/network/mosque_scope.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_feedback.dart';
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
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import '../../workspace/presentation/mosque_context_cubit.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  List<Map<String, dynamic>> _items = const [];
  Map<String, dynamic>? _inviteCodes;
  int? _studentCount;
  int? _circleCount;
  int? _pendingEnrollments;
  int? _overduePayments;
  bool _loading = true;
  String? _error;
  List<LookupOption> _mosques = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final role = normalizeRole(
      context.read<AuthSessionCubit>().state.mapOrNull(
            authenticated: (s) => s.session.role,
          ) ??
          '',
    );
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (role == 'SUPER_ADMIN') {
        final mosques = await getIt<LookupRepository>().mosques();
        if (!mounted) return;
        setState(() => _mosques = mosques);
        if (mosques.isNotEmpty &&
            context.read<MosqueContextCubit>().state == null) {
          context.read<MosqueContextCubit>().select(mosques.first.id);
        }
      }
      await _loadStats();
      if (role == 'MOSQUE_ADMIN') {
        final requests = await getIt<MutationClient>().getListAll(
          '/api/v1/mosque-admins/join-requests',
        );
        Map<String, dynamic>? codes;
        try {
          codes = await getIt<MutationClient>().getMap(
            '/api/v1/mosques/invite-codes',
          );
        } on Failure {
          codes = null;
        }
        if (!mounted) return;
        setState(() {
          _items = requests;
          _inviteCodes = codes;
          _loading = false;
        });
      } else {
        final stuck = await getIt<MutationClient>().getListAll(
          '/api/v1/admin/stuck-work',
        );
        if (!mounted) return;
        setState(() {
          _items = stuck;
          _loading = false;
        });
      }
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _loadStats() async {
    try {
      final role = normalizeRole(
        context.read<AuthSessionCubit>().state.mapOrNull(
              authenticated: (s) => s.session.role,
            ) ??
            '',
      );
      final mosqueId = currentMosqueId(context);
      if (role == 'SUPER_ADMIN' && (mosqueId == null || mosqueId.isEmpty)) {
        return;
      }
      var students = await getIt<MutationClient>().getListAll(
        '/api/v1/students',
      );
      var circles = await getIt<MutationClient>().getListAll('/api/v1/circles');
      var enrollments = await getIt<MutationClient>().getListAll(
        '/api/v1/enrollments',
      );
      var payments = mosqueId != null && mosqueId.isNotEmpty
          ? await getIt<MutationClient>().getListAll(
              '/api/v1/payments/mosque/$mosqueId',
            )
          : await getIt<MutationClient>().getListAll('/api/v1/payments');
      if (mosqueId != null && mosqueId.isNotEmpty) {
        students = students
            .where(
              (row) => recordMatchesSelectedMosque(
                raw: row,
                selectedMosqueId: mosqueId,
              ),
            )
            .toList(growable: false);
        circles = circles
            .where(
              (row) => recordMatchesSelectedMosque(
                raw: row,
                selectedMosqueId: mosqueId,
              ),
            )
            .toList(growable: false);
        final circleMosqueById = {
          for (final circle in circles)
            if ('${circle['id'] ?? ''}'.isNotEmpty)
              '${circle['id']}': '${circle['mosqueId'] ?? mosqueId}',
        };
        enrollments = enrollments
            .where(
              (row) => recordMatchesSelectedMosque(
                raw: row,
                selectedMosqueId: mosqueId,
                circleMosqueById: circleMosqueById,
              ),
            )
            .toList(growable: false);
      }
      if (!mounted) return;
      setState(() {
        _studentCount = students.length;
        _circleCount = circles.length;
        _pendingEnrollments = enrollments
            .where((row) => '${row['status'] ?? ''}'.toUpperCase() == 'PENDING')
            .length;
        _overduePayments = payments
            .where((row) => '${row['status'] ?? ''}'.toUpperCase() == 'OVERDUE')
            .length;
      });
    } on Failure {
      // Stats are supplementary; join requests / stuck work still load.
    }
  }

  Future<void> _review(String id, {required bool approve}) async {
    try {
      await getIt<MutationClient>().post(
        '/api/v1/mosque-admins/join-requests/$id/${approve ? 'approve' : 'reject'}',
      );
      await _load();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = normalizeRole(
      context.select<AuthSessionCubit, String>(
        (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
      ),
    );
    return LanternPage(
      title: l10n.navAdmin,
      actions: [
        IconButton(
          tooltip: l10n.refresh,
          onPressed: _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(DarbSpace.pageGutter),
              child: DarbSkeletonList(rows: 6),
            )
          : _error != null
          ? DarbMessagePane(
              icon: Icons.error_outline,
              title: l10n.loadFailed,
              body: _error,
              actionLabel: l10n.retry,
              onAction: _load,
            )
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.xl,
              ),
              children: [
                if (role == 'SUPER_ADMIN' && _mosques.isNotEmpty) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value:
                        context.watch<MosqueContextCubit>().state ??
                        _mosques.first.id,
                    onChanged: (_) => _load(),
                  ),
                  const SizedBox(height: DarbSpace.lg),
                ],
                DarbSectionHeader(title: l10n.adminOverview),
                _StatGrid(
                  students: _studentCount,
                  circles: _circleCount,
                  pending: _pendingEnrollments,
                  overdue: _overduePayments,
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(
                  title: role == 'MOSQUE_ADMIN'
                      ? l10n.adminJoinRequests
                      : l10n.adminNeedsAttention,
                ),
                if (_items.isEmpty)
                  DarbMessagePane(
                    icon: Icons.inbox_outlined,
                    title: role == 'MOSQUE_ADMIN'
                        ? l10n.adminEmptyJoinRequests
                        : l10n.emptyList,
                  )
                else
                  for (final item in _items) ...[
                    _DecisionCard(
                      item: item,
                      mosqueAdmin: role == 'MOSQUE_ADMIN',
                      onOpen: () {
                        final mosqueId = item['mosqueId']?.toString();
                        if (role == 'SUPER_ADMIN' &&
                            mosqueId != null &&
                            mosqueId.isNotEmpty) {
                          context.push('/mosques/$mosqueId');
                        }
                      },
                      onApprove: () => _review('${item['id']}', approve: true),
                      onReject: () => _review('${item['id']}', approve: false),
                    ),
                    const SizedBox(height: DarbSpace.sm),
                  ],
                if (_inviteCodes != null) ...[
                  const SizedBox(height: DarbSpace.md),
                  InviteCodesCard(codes: _inviteCodes),
                ],
              ],
            ),
    );
  }
}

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
      _StatCell(label: l10n.adminStatStudents, value: students),
      _StatCell(label: l10n.adminStatCircles, value: circles),
      _StatCell(
        label: l10n.adminStatPendingEnrollments,
        value: pending,
        toneWhenPositive: StatusTone.warning,
      ),
      _StatCell(
        label: l10n.adminStatOverduePayments,
        value: overdue,
        toneWhenPositive: StatusTone.danger,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
        final rows = constraints.maxWidth < 360 || scale > 1.15;
        if (rows) {
          return Column(
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) const SizedBox(height: DarbSpace.sm),
                _StatRow(
                  label: cells[i].label,
                  value: cells[i].value,
                  toneWhenPositive: cells[i].toneWhenPositive,
                ),
              ],
            ],
          );
        }
        return Column(
          children: [
            _StatPair(left: cells[0], right: cells[1]),
            const SizedBox(height: DarbSpace.sm),
            _StatPair(left: cells[2], right: cells[3]),
          ],
        );
      },
    );
  }
}

class _StatPair extends StatelessWidget {
  const _StatPair({required this.left, required this.right});

  final _StatCell left;
  final _StatCell right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: DarbSpace.sm),
          Expanded(child: right),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.toneWhenPositive,
  });

  final String label;
  final int? value;
  final StatusTone? toneWhenPositive;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final toned = toneWhenPositive != null && (value ?? 0) > 0;
    final colors = toned ? toneColors(tokens, toneWhenPositive!) : null;
    return DarbCard(
      tone: DarbCardTone.sunken,
      padding: const EdgeInsets.all(DarbSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value == null ? '—' : '$value',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: colors?.foreground ?? tokens.ink,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
          const SizedBox(height: DarbSpace.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: toned ? colors!.foreground : tokens.muted),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.toneWhenPositive,
  });

  final String label;
  final int? value;
  final StatusTone? toneWhenPositive;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final toned = toneWhenPositive != null && (value ?? 0) > 0;
    final colors = toned ? toneColors(tokens, toneWhenPositive!) : null;
    return DarbCard(
      tone: DarbCardTone.sunken,
      padding: const EdgeInsets.all(DarbSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: toned ? colors!.foreground : tokens.muted),
            ),
          ),
          const SizedBox(width: DarbSpace.sm),
          Text(
            value == null ? '—' : '$value',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: colors?.foreground ?? tokens.ink,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.item,
    required this.mosqueAdmin,
    required this.onOpen,
    required this.onApprove,
    required this.onReject,
  });

  final Map<String, dynamic> item;
  final bool mosqueAdmin;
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
        statusLabel.isNotEmpty && (mosqueAdmin || summary.isEmpty);
    final card = DarbCard(
      onTap: mosqueAdmin ? null : onOpen,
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
          if (mosqueAdmin) ...[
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
