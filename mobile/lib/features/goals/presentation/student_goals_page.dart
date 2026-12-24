import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/nav/role_nav.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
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
  final _targetSurah = TextEditingController();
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
    _targetSurah.dispose();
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
      final scopedMosque = mosqueId ??
          currentMosqueId(context) ??
          (needsMosquePicker(context) && mosques.isNotEmpty
              ? mosques.first.id
              : null);
      final goals = await getIt<MutationClient>().getListAll(
        '/api/v1/goals/student/${widget.studentId}',
      );
      final enrollments = await getIt<LookupRepository>()
          .enrollments(studentId: widget.studentId);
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
      final surah = int.tryParse(_targetSurah.text.trim());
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
      _targetSurah.clear();
      _targetJuz.clear();
      _dueDate.clear();
      await _load();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final role = context.select<AuthSessionCubit, String>(
      (c) => c.state.mapOrNull(authenticated: (s) => s.session.role) ?? '',
    );
    final canMutate = roleCanMutateStaff(role);
    return LanternPage(
      title: l10n.goalsTitle,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (canMutate) ...[
                      if (needsMosquePicker(context)) ...[
                        MosqueScopePicker(
                          options: _mosques,
                          value: _mosqueId,
                          onChanged: (o) {
                            setState(() => _mosqueId = o?.id);
                            _load(mosqueId: o?.id);
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                      EntityPickerField(
                        label: l10n.fieldCircle,
                        options: _circles,
                        value: _circleId,
                        onChanged: (o) => setState(() => _circleId = o?.id),
                      ),
                      const SizedBox(height: 8),
                      LanternField(controller: _title, label: l10n.fieldGoalTitle),
                      const SizedBox(height: 8),
                      LanternField(
                        controller: _targetSurah,
                        label: l10n.fieldTargetSurah,
                        requiredField: false,
                      ),
                      const SizedBox(height: 8),
                      LanternField(
                        controller: _targetJuz,
                        label: l10n.fieldTargetJuz,
                        requiredField: false,
                      ),
                      const SizedBox(height: 8),
                      LanternField(
                        controller: _dueDate,
                        label: l10n.fieldDueDate,
                        requiredField: false,
                      ),
                      const SizedBox(height: 8),
                      LanternSubmitButton(
                        label: l10n.createGoal,
                        onPressed: _create,
                      ),
                      const SizedBox(height: 16),
                    ],
                    for (final goal in _goals)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(tokens.radius),
                          border: Border.all(color: tokens.surfaceBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${goal['title'] ?? ''}'),
                                  Text(
                                    [
                                      enumLabel(l10n, '${goal['status'] ?? ''}'),
                                      if (goal['targetSurah'] != null)
                                        l10n.surahTitle('${goal['targetSurah']}'),
                                      if (goal['targetJuz'] != null)
                                        l10n.juzTitle('${goal['targetJuz']}'),
                                      if ('${goal['dueDate'] ?? ''}'.isNotEmpty)
                                        '${goal['dueDate']}',
                                    ].join(' · '),
                                    style: TextStyle(color: tokens.muted),
                                  ),
                                ],
                              ),
                            ),
                            if (canMutate && goal['status'] != 'COMPLETED')
                              TextButton(
                                onPressed: () => _complete('${goal['id']}'),
                                child: Text(l10n.markComplete),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }
}
