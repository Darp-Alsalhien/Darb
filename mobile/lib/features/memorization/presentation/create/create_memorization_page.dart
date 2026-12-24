import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../core/ui/lookup_scope.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../../workspace/presentation/mosque_context_cubit.dart';
import '../../../workspace/presentation/workspace_cubit.dart';
import '../../../workspace/presentation/workspace_state.dart';
import '../../domain/entities/memorization_session.dart';
import 'create_memorization_cubit.dart';
import 'create_memorization_state.dart';

/// Create memorization session form (Lantern Night via [AppThemeTokens]).
///
/// Cubit is constructor-injected (DI wiring lands in a later task).
class CreateMemorizationPage extends StatelessWidget {
  const CreateMemorizationPage({required this.cubit, super.key});

  final CreateMemorizationCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: const _CreateMemorizationView(),
    );
  }
}

class _CreateMemorizationView extends StatefulWidget {
  const _CreateMemorizationView();

  @override
  State<_CreateMemorizationView> createState() =>
      _CreateMemorizationViewState();
}

class _CreateMemorizationViewState extends State<_CreateMemorizationView> {
  final _formKey = GlobalKey<FormState>();
  String? _studentId;
  String? _circleId;
  String? _teacherId;
  String? _mosqueId;
  List<LookupOption> _mosques = const [];
  List<LookupOption> _students = const [];
  List<LookupOption> _allCircles = const [];
  List<LookupOption> _circles = const [];
  List<LookupOption> _enrollments = const [];
  List<LookupOption> _teachers = const [];
  final _surahNumber = TextEditingController(text: '1');
  final _ayahFrom = TextEditingController(text: '1');
  final _ayahTo = TextEditingController(text: '7');
  final _sessionDate = TextEditingController();
  final _tajweedScore = TextEditingController();
  final _teacherNotes = TextEditingController();

  RecitationGrade? _grade = RecitationGrade.good;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _sessionDate.text =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLookups());
  }

  Future<void> _loadLookups({String? mosqueId}) async {
    if (!mounted) return;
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
      if (scopedMosque != null && scopedMosque.isNotEmpty) {
        context.read<MosqueContextCubit>().select(scopedMosque);
      }
      final students = await getIt<LookupRepository>().students(
        mosqueId: scopedMosque,
      );
      final circles = await getIt<LookupRepository>().circles(
        mosqueId: scopedMosque,
      );
      final teachers = await getIt<LookupRepository>().teachers(
        mosqueId: scopedMosque,
      );
      final enrollments = await getIt<LookupRepository>().enrollments(
        mosqueId: scopedMosque,
      );
      if (!mounted) return;
      final profile = context.read<WorkspaceCubit>().state.mapOrNull(
        ready: (s) => s.profile,
      );
      final circleIds = circles.map((circle) => circle.id).toSet();
      final enrollment = firstActiveEnrollment(
        enrollments,
        circleIds: circleIds,
      );
      setState(() {
        _mosques = mosques;
        _mosqueId = scopedMosque;
        _students = students;
        _allCircles = circles;
        _enrollments = enrollments;
        _teachers = teachers;
        _studentId ??=
            enrollment?.extra['studentId'] ??
            (students.isEmpty ? null : students.first.id);
        _circles = circlesForStudent(circles, enrollments, _studentId);
        _circleId ??=
            enrollment?.extra['circleId'] ??
            (_circles.isEmpty ? null : _circles.first.id);
        if (_circleId != null &&
            _circles.every((circle) => circle.id != _circleId)) {
          _circleId = _circles.isEmpty ? null : _circles.first.id;
        }
        _teacherId =
            profile?.teacherId ??
            _circles
                .where((circle) => circle.id == _circleId)
                .map((circle) => circle.extra['teacherId'])
                .whereType<String>()
                .firstOrNull ??
            (teachers.isEmpty ? null : teachers.first.id);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void dispose() {
    _surahNumber.dispose();
    _ayahFrom.dispose();
    _ayahTo.dispose();
    _sessionDate.dispose();
    _tajweedScore.dispose();
    _teacherNotes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return BlocConsumer<CreateMemorizationCubit, CreateMemorizationState>(
      listenWhen: (prev, next) =>
          (!prev.success && next.success) ||
          (prev.errorMessage != next.errorMessage && next.errorMessage != null),
      listener: (context, state) {
        if (state.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.createMemorizationSuccess)),
          );
          if (context.canPop()) context.pop();
        }
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.createMemorizationTitle,
          bottomBar: LanternSubmitButton(
            label: l10n.createMemorizationSubmit,
            busy: state.submitting,
            onPressed: state.submitting ? null : () => _submit(context),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.lg,
              ),
              children: [
                if (state.errorMessage != null) ...[
                  Text(
                    state.errorMessage!,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: tokens.danger),
                  ),
                  const SizedBox(height: DarbSpace.md),
                ],
                DarbSectionHeader(title: l10n.sectionWho),
                const SizedBox(height: DarbSpace.xs),
                if (needsMosquePicker(context)) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value: _mosqueId,
                    onChanged: (o) {
                      setState(() {
                        _mosqueId = o?.id;
                        _studentId = null;
                        _circleId = null;
                        _teacherId = null;
                      });
                      _loadLookups(mosqueId: o?.id);
                    },
                  ),
                  const SizedBox(height: DarbSpace.sm),
                ],
                EntityPickerField(
                  label: l10n.fieldStudent,
                  options: _students,
                  value: _studentId,
                  onChanged: (o) => setState(() {
                    _studentId = o?.id;
                    _circles = circlesForStudent(
                      _allCircles,
                      _enrollments,
                      _studentId,
                    );
                    if (_circleId == null ||
                        _circles.every((circle) => circle.id != _circleId)) {
                      _circleId = _circles.isEmpty ? null : _circles.first.id;
                      final teacherId = _circles
                          .where((circle) => circle.id == _circleId)
                          .map((circle) => circle.extra['teacherId'])
                          .whereType<String>()
                          .firstOrNull;
                      if (teacherId != null && teacherId.isNotEmpty) {
                        _teacherId = teacherId;
                      }
                    }
                  }),
                ),
                const SizedBox(height: DarbSpace.sm),
                EntityPickerField(
                  label: l10n.fieldCircle,
                  options: _circles,
                  value: _circleId,
                  onChanged: (o) {
                    setState(() {
                      _circleId = o?.id;
                      final teacherId = o?.extra['teacherId'];
                      if (teacherId != null && teacherId.isNotEmpty) {
                        _teacherId = teacherId;
                      }
                      final matching = _enrollments.where(
                        (enrollment) =>
                            enrollment.extra['circleId'] == _circleId &&
                            (enrollment.extra['status'] ??
                                        enrollment.subtitle ??
                                        'ACTIVE')
                                    .toUpperCase() ==
                                'ACTIVE',
                      );
                      if (_studentId == null ||
                          matching.every(
                            (enrollment) =>
                                enrollment.extra['studentId'] != _studentId,
                          )) {
                        final next = matching.isEmpty
                            ? null
                            : matching.first.extra['studentId'];
                        if (next != null && next.isNotEmpty) {
                          _studentId = next;
                          _circles = circlesForStudent(
                            _allCircles,
                            _enrollments,
                            _studentId,
                          );
                        }
                      }
                    });
                  },
                ),
                const SizedBox(height: DarbSpace.sm),
                EntityPickerField(
                  label: l10n.fieldTeacher,
                  options: _teachers,
                  value: _teacherId,
                  onChanged: (o) => setState(() => _teacherId = o?.id),
                ),
                const SizedBox(height: DarbSpace.sm),
                DarbDateField(
                  controller: _sessionDate,
                  label: l10n.fieldSessionDate,
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionPassage),
                const SizedBox(height: DarbSpace.xs),
                LanternField(
                  controller: _surahNumber,
                  label: l10n.fieldSurahNumber,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: DarbSpace.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LanternField(
                        controller: _ayahFrom,
                        label: l10n.fieldAyahFrom,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: DarbSpace.sm),
                    Expanded(
                      child: LanternField(
                        controller: _ayahTo,
                        label: l10n.fieldAyahTo,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbChoiceField<RecitationGrade>(
                  label: l10n.fieldGradeOptional,
                  values: RecitationGrade.values,
                  labelOf: (g) => enumLabel(l10n, g.apiValue),
                  selected: _grade ?? RecitationGrade.good,
                  requiredField: false,
                  enabled: !state.submitting,
                  toneOf: (g) => toneForStatus(g.apiValue),
                  onChanged: (value) => setState(() => _grade = value),
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                const SizedBox(height: DarbSpace.xs),
                LanternField(
                  controller: _tajweedScore,
                  label: l10n.fieldTajweedOptional,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(
                  controller: _teacherNotes,
                  label: l10n.fieldTeacherNotesOptional,
                  requiredField: false,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final surah = int.tryParse(_surahNumber.text.trim());
    final from = int.tryParse(_ayahFrom.text.trim());
    final to = int.tryParse(_ayahTo.text.trim());
    if (surah == null || from == null || to == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).memorizationNumbersInvalid,
          ),
        ),
      );
      return;
    }

    final scoreText = _tajweedScore.text.trim();
    final score = scoreText.isEmpty ? null : int.tryParse(scoreText);

    if (_studentId == null || _circleId == null || _teacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
      );
      return;
    }
    if (!isIsoLocalDate(_sessionDate.text)) {
      showInvalidDateSnack(context);
      return;
    }
    context.read<CreateMemorizationCubit>().submit(
      studentId: _studentId!,
      circleId: _circleId!,
      teacherId: _teacherId!,
      surahNumber: surah,
      ayahFrom: from,
      ayahTo: to,
      sessionDate: _sessionDate.text,
      grade: _grade,
      tajweedScore: score,
      teacherNotes: _teacherNotes.text,
    );
  }
}
