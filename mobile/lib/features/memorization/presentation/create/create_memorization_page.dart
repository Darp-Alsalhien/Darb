import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/form_guards.dart';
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
  const CreateMemorizationPage({
    required this.cubit,
    super.key,
  });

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
      final mosques =
          needsMosquePicker(context) ? await loadMosqueOptions() : const <LookupOption>[];
      if (!mounted) return;
      final scopedMosque = mosqueId ??
          currentMosqueId(context) ??
          (needsMosquePicker(context) && mosques.isNotEmpty
              ? mosques.first.id
              : null);
      if (scopedMosque != null && scopedMosque.isNotEmpty) {
        context.read<MosqueContextCubit>().select(scopedMosque);
      }
      final students =
          await getIt<LookupRepository>().students(mosqueId: scopedMosque);
      final circles =
          await getIt<LookupRepository>().circles(mosqueId: scopedMosque);
      final teachers =
          await getIt<LookupRepository>().teachers(mosqueId: scopedMosque);
      final enrollments = await getIt<LookupRepository>()
          .enrollments(mosqueId: scopedMosque);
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
        _studentId ??= enrollment?.extra['studentId'] ??
            (students.isEmpty ? null : students.first.id);
        _circles = circlesForStudent(circles, enrollments, _studentId);
        _circleId ??= enrollment?.extra['circleId'] ??
            (_circles.isEmpty ? null : _circles.first.id);
        if (_circleId != null &&
            _circles.every((circle) => circle.id != _circleId)) {
          _circleId = _circles.isEmpty ? null : _circles.first.id;
        }
        _teacherId = profile?.teacherId ??
            _circles
                .where((circle) => circle.id == _circleId)
                .map((circle) => circle.extra['teacherId'])
                .whereType<String>()
                .firstOrNull ??
            (teachers.isEmpty ? null : teachers.first.id);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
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
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.createMemorizationTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: BlocConsumer<CreateMemorizationCubit, CreateMemorizationState>(
        listenWhen: (prev, next) =>
            (!prev.success && next.success) ||
            (prev.errorMessage != next.errorMessage &&
                next.errorMessage != null),
        listener: (context, state) {
          if (state.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.createMemorizationSuccess)),
            );
            if (context.canPop()) context.pop();
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.errorMessage != null) ...[
                    _ErrorBanner(
                      message: state.errorMessage!,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 16),
                  ],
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
                    const SizedBox(height: 12),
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
                        _circleId =
                            _circles.isEmpty ? null : _circles.first.id;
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
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 12),
                  EntityPickerField(
                    label: l10n.fieldTeacher,
                    options: _teachers,
                    value: _teacherId,
                    onChanged: (o) => setState(() => _teacherId = o?.id),
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _surahNumber,
                    label: l10n.fieldSurahNumber,
                    tokens: tokens,
                    requiredMessage: l10n.fieldRequired,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _ayahFrom,
                    label: l10n.fieldAyahFrom,
                    tokens: tokens,
                    requiredMessage: l10n.fieldRequired,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _ayahTo,
                    label: l10n.fieldAyahTo,
                    tokens: tokens,
                    requiredMessage: l10n.fieldRequired,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _sessionDate,
                    label: l10n.fieldSessionDate,
                    tokens: tokens,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<RecitationGrade>(
                    initialValue: _grade ?? RecitationGrade.good,
                    decoration: InputDecoration(
                      labelText: l10n.fieldGradeOptional,
                      filled: true,
                      fillColor: tokens.fieldFill,
                    ),
                    dropdownColor: tokens.surface,
                    items: [
                      ...RecitationGrade.values.map(
                        (g) => DropdownMenuItem<RecitationGrade>(
                          value: g,
                          child: Text(enumLabel(l10n, g.apiValue)),
                        ),
                      ),
                    ],
                    onChanged: state.submitting
                        ? null
                        : (value) => setState(() => _grade = value),
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _tajweedScore,
                    label: l10n.fieldTajweedOptional,
                    tokens: tokens,
                    keyboardType: TextInputType.number,
                    required: false,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _teacherNotes,
                    label: l10n.fieldTeacherNotesOptional,
                    tokens: tokens,
                    required: false,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: tokens.lantern,
                      foregroundColor: tokens.ink,
                    ),
                    onPressed:
                        state.submitting ? null : () => _submit(context),
                    child: state.submitting
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: NuqtaLoader(
                              size: 8,
                              color: tokens.onLantern,
                            ),
                          )
                        : Text(
                            l10n.createMemorizationSubmit,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: tokens.ink,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required AppThemeTokens tokens,
    String? requiredMessage,
    TextInputType? keyboardType,
    bool required = true,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: tokens.ink),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: tokens.fieldFill,
      ),
      validator: (value) {
        if (!required) return null;
        if (value == null || value.trim().isEmpty) {
          return requiredMessage ?? AppLocalizations.of(context).fieldRequired;
        }
        return null;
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
          content: Text(AppLocalizations.of(context).memorizationNumbersInvalid),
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.tokens,
  });

  final String message;
  final AppThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: tokens.lantern),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: tokens.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
