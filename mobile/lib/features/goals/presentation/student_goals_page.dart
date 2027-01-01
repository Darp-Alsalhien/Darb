import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_chrome.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_fields.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/quran/surahs.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../core/ui/surah_picker_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';

class StudentGoalsPage extends StatefulWidget {
  const StudentGoalsPage({required this.studentId, super.key});

  final String studentId;

  @override
  State<StudentGoalsPage> createState() => _StudentGoalsPageState();
}

class _StudentGoalsPageState extends State<StudentGoalsPage> {
  final _title = TextEditingController();
  int? _targetSurah;
  final _targetJuz = TextEditingController();
  final _dueDate = TextEditingController();
  List<Map<String, dynamic>> _goals = const [];
  List<LookupOption> _mosques = const [];
  List<LookupOption> _circles = const [];
  String? _mosqueId;
  String? _circleId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _title.dispose();
    _targetJuz.dispose();
    _dueDate.dispose();
    super.dispose();
  }

  Future<void> _load({String? mosqueId}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final mosques = needsMosquePicker(context)
          ? await loadMosqueOptions()
          : const <LookupOption>[];
      if (!mounted) return;
      final scopedMosque =
          mosqueId ??
          currentMosqueId(context) ??
          (needsMosquePicker(context) && mosques.isNotEmpty
              ? mosques.first.id
              : null);
      final goals = await getIt<MutationClient>().getListAll(
        '/api/v1/goals/student/${widget.studentId}',
      );
      final enrollments = await getIt<LookupRepository>().enrollments(
        studentId: widget.studentId,
      );
      final enrolledCircleIds = enrollments
          .map((item) => item.extra['circleId'])
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet();
      final circles = await getIt<LookupRepository>().circles(
        mosqueId: scopedMosque,
      );
      final scoped = enrolledCircleIds.isEmpty
          ? circles
          : circles
                .where((circle) => enrolledCircleIds.contains(circle.id))
                .toList(growable: false);
      if (!mounted) return;
      setState(() {
        _mosques = mosques;
        _mosqueId = scopedMosque;
        _goals = goals;
        _circles = scoped;
        _circleId ??= scoped.isEmpty ? null : scoped.first.id;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _create() async {
    final circleId = _circleId;
    if (circleId == null || _title.text.trim().isEmpty) return;
    final due = _dueDate.text.trim();
    if (due.isNotEmpty && !isIsoLocalDate(due)) {
      showInvalidDateSnack(context);
      return;
    }
    try {
      final surah = _targetSurah;
      final juz = int.tryParse(_targetJuz.text.trim());
      await getIt<MutationClient>().post('/api/v1/goals', {
        'studentId': widget.studentId,
        'circleId': circleId,
        'title': _title.text.trim(),
        'status': 'IN_PROGRESS',
        'targetSurah': ?surah,
        'targetJuz': ?juz,
        if (due.isNotEmpty) 'dueDate': due,
      });
      _title.clear();
      _targetSurah = null;
      _targetJuz.clear();
      _dueDate.clear();
      await _load();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _complete(String id) async {
    try {
      await getIt<MutationClient>().put('/api/v1/goals/$id', {
        'status': 'COMPLETED',
      });
      await _load();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _openCreateSheet() async {
    final l10n = AppLocalizations.of(context);
    await showDarbSheet<void>(
      context: context,
      title: l10n.createGoal,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (needsMosquePicker(context)) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value: _mosqueId,
                    onChanged: (o) {
                      setState(() => _mosqueId = o?.id);
                      setSheetState(() {});
                      _load(mosqueId: o?.id);
                    },
                  ),
                  const SizedBox(height: DarbSpace.sm),
                ],
                EntityPickerField(
                  label: l10n.fieldCircle,
                  options: _circles,
                  value: _circleId,
                  onChanged: (o) {
                    setState(() => _circleId = o?.id);
                    setSheetState(() {});
                  },
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(controller: _title, label: l10n.fieldGoalTitle),
                const SizedBox(height: DarbSpace.sm),
                SurahPickerField(
                  label: l10n.fieldTargetSurah,
                  requiredField: false,
                  emptyLabel: l10n.noSurah,
                  value: _targetSurah,
                  onChanged: (surah) =>
                      setSheetState(() => _targetSurah = surah),
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(
                  controller: _targetJuz,
                  label: l10n.fieldTargetJuz,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: DarbSpace.sm),
                DarbDateField(
                  controller: _dueDate,
                  label: l10n.fieldDueDate,
                  requiredField: false,
                  allowClear: true,
                ),
                const SizedBox(height: DarbSpace.lg),
                LanternSubmitButton(
                  label: l10n.createGoal,
                  onPressed: () async {
                    await _create();
                    if (sheetContext.mounted && _title.text.isEmpty) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final canMutate = roleCanMutateStaff(role);
    final inProgress = [
      for (final goal in _goals)
        if ('${goal['status'] ?? ''}' != 'COMPLETED') goal,
    ];
    final completed = [
      for (final goal in _goals)
        if ('${goal['status'] ?? ''}' == 'COMPLETED') goal,
    ];
    return LanternPage(
      title: l10n.goalsTitle,
      bottomBar: canMutate && !_loading && _error == null
          ? LanternSubmitButton(
              label: l10n.createGoal,
              onPressed: _openCreateSheet,
            )
          : null,
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(DarbSpace.pageGutter),
              child: DarbSkeletonList(rows: 4),
            )
          : _error != null
          ? DarbMessagePane(
              icon: Icons.error_outline,
              title: _error!,
              actionLabel: l10n.retry,
              onAction: () => _load(mosqueId: _mosqueId),
            )
          : _goals.isEmpty
          ? DarbMessagePane(
              icon: Icons.flag_outlined,
              title: l10n.goalsEmpty,
              body: l10n.goalsEmptyHint,
            )
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.lg,
              ),
              children: [
                if (inProgress.isNotEmpty)
                  DarbGroup(
                    title: l10n.statusInProgress,
                    children: [
                      for (final goal in inProgress)
                        _GoalTile(
                          goal: goal,
                          canComplete: canMutate,
                          onComplete: () => _complete('${goal['id']}'),
                        ),
                    ],
                  ),
                if (inProgress.isNotEmpty && completed.isNotEmpty)
                  const SizedBox(height: DarbSpace.lg),
                if (completed.isNotEmpty)
                  DarbGroup(
                    title: l10n.statusCompleted,
                    children: [
                      for (final goal in completed)
                        _GoalTile(
                          goal: goal,
                          canComplete: false,
                          onComplete: () {},
                        ),
                    ],
                  ),
              ],
            ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.canComplete,
    required this.onComplete,
  });

  final Map<String, dynamic> goal;
  final bool canComplete;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final status = '${goal['status'] ?? ''}';
    final target = [
      if (goal['targetSurah'] != null)
        l10n.surahTitle(surahName(goal['targetSurah'], l10n.localeName)),
      if (goal['targetJuz'] != null) l10n.juzTitle('${goal['targetJuz']}'),
    ].join(' · ');
    final due = '${goal['dueDate'] ?? ''}'.split('T').first;
    final hasStatus = status.trim().isNotEmpty;
    final hasMeta = hasStatus || due.isNotEmpty;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DarbSpace.md,
        DarbSpace.md,
        DarbSpace.md,
        DarbSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${goal['title'] ?? ''}', style: theme.textTheme.titleMedium),
          if (target.isNotEmpty) ...[
            const SizedBox(height: DarbSpace.xs),
            Text(target, style: theme.textTheme.headlineSmall),
          ],
          if (hasMeta) ...[
            const SizedBox(height: DarbSpace.sm),
            Wrap(
              spacing: DarbSpace.xs,
              runSpacing: DarbSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasStatus)
                  StatusPill(
                    label: statusLabel(l10n, status),
                    tone: toneForStatus(status),
                  ),
                if (due.isNotEmpty)
                  Text(
                    _displayDue(context, due),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.muted,
                    ),
                  ),
              ],
            ),
          ],
          if (canComplete && status != 'COMPLETED') ...[
            const SizedBox(height: DarbSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: onComplete,
                style: FilledButton.styleFrom(minimumSize: const Size(44, 44)),
                child: Text(l10n.markComplete),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _displayDue(BuildContext context, String raw) {
  final parsed = parseIsoDate(raw);
  if (parsed == null) return raw;
  return DateFormat.yMMMd(Localizations.localeOf(context).toString())
      .format(parsed);
}
