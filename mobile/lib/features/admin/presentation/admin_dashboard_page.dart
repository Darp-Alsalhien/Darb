import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/network/mosque_scope.dart';
import '../../../core/ui/darb_mark.dart';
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
        final requests = await getIt<MutationClient>()
            .getListAll('/api/v1/mosque-admins/join-requests');
        Map<String, dynamic>? codes;
        try {
          codes = await getIt<MutationClient>()
              .getMap('/api/v1/mosques/invite-codes');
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
        final stuck = await getIt<MutationClient>()
            .getListAll('/api/v1/admin/stuck-work');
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
      var students =
          await getIt<MutationClient>().getListAll('/api/v1/students');
      var circles = await getIt<MutationClient>().getListAll('/api/v1/circles');
      var enrollments =
          await getIt<MutationClient>().getListAll('/api/v1/enrollments');
      var payments = mosqueId != null && mosqueId.isNotEmpty
          ? await getIt<MutationClient>()
              .getListAll('/api/v1/payments/mosque/$mosqueId')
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final role = normalizeRole(
      context.select<AuthSessionCubit, String>(
        (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
      ),
    );
    return LanternPage(
      title: l10n.navAdmin,
      actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ],
      child: _loading
          ? const Center(child: NuqtaLoader())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (role == 'SUPER_ADMIN' && _mosques.isNotEmpty) ...[
                      MosqueScopePicker(
                        options: _mosques,
                        value: context.watch<MosqueContextCubit>().state ??
                            _mosques.first.id,
                        onChanged: (_) => _load(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatChip(
                          label: l10n.adminStatStudents,
                          value: _studentCount,
                        ),
                        _StatChip(
                          label: l10n.adminStatCircles,
                          value: _circleCount,
                        ),
                        _StatChip(
                          label: l10n.adminStatPendingEnrollments,
                          value: _pendingEnrollments,
                        ),
                        _StatChip(
                          label: l10n.adminStatOverduePayments,
                          value: _overduePayments,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_inviteCodes != null) ...[
                      InviteCodesCard(codes: _inviteCodes),
                      const SizedBox(height: 16),
                    ],
                    if (_items.isEmpty)
                      Text(l10n.emptyList, style: TextStyle(color: tokens.muted)),
                    for (final item in _items)
                      Card(
                        color: tokens.surface,
                        child: ListTile(
                          title: Text(
                            '${item['summary'] ?? item['userFullName'] ?? item['mosqueName'] ?? item['id']}',
                          ),
                          subtitle: Text(
                            '${item['status'] ?? item['kind'] ?? item['userEmail'] ?? ''}',
                          ),
                          onTap: () {
                            final mosqueId = item['mosqueId']?.toString();
                            if (role == 'SUPER_ADMIN' &&
                                mosqueId != null &&
                                mosqueId.isNotEmpty) {
                              context.push('/mosques/$mosqueId');
                            }
                          },
                          trailing: role == 'MOSQUE_ADMIN'
                              ? Wrap(
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          _review('${item['id']}', approve: true),
                                      child: Text(l10n.approve),
                                    ),
                                    TextButton(
                                      onPressed: () => _review(
                                        '${item['id']}',
                                        approve: false,
                                      ),
                                      child: Text(l10n.reject),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: tokens.muted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value == null ? '—' : '$value',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
