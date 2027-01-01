import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_feedback.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../core/ui/surah_picker_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../journey/domain/repositories/journey_repository.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../workspace/presentation/workspace_cubit.dart';
import '../../../workspace/presentation/workspace_state.dart';
import '../create/create_memorization_cubit.dart';
import '../create/create_memorization_state.dart';

/// A student logs what they recited. No grade or tajweed score: the teacher
/// gives those later.
class StudentRecitationPage extends StatefulWidget {
  const StudentRecitationPage({required this.cubit, super.key});

  final CreateMemorizationCubit cubit;

  @override
  State<StudentRecitationPage> createState() => _StudentRecitationPageState();
}

class _StudentRecitationPageState extends State<StudentRecitationPage> {
  final _formKey = GlobalKey<FormState>();
  int? _surah;
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _date = TextEditingController();
  List<LookupOption> _circles = const [];
  String? _circleId;
  String? _studentId;
  String? _loadError;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date.text =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final studentId = context.read<WorkspaceCubit>().state.mapOrNull(
      ready: (s) => s.profile?.studentId,
    );
    try {
      final circles = studentId == null
          ? const <LookupOption>[]
          : [
              for (final c
                  in (await getIt<JourneyRepository>().journey(
                    studentId,
                  )).circles)
                LookupOption(id: c.id, label: c.name),
            ];
      if (!mounted) return;
      setState(() {
        _studentId = studentId;
        _circles = circles;
        _circleId = circles.isEmpty ? null : circles.first.id;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
    final surah = _surah;
    final from = int.tryParse(_from.text.trim());
    final to = int.tryParse(_to.text.trim());
    if (surah == null ||
        surah < 1 ||
        surah > 114 ||
        from == null ||
        to == null ||
        from < 1 ||
        to < from) {
      return say(l10n.memorizationNumbersInvalid);
    }
    if (!isIsoLocalDate(_date.text)) return showInvalidDateSnack(context);
    try {
      final circle = await getIt<MutationClient>().getMap(
        '/api/v1/circles/$_circleId',
      );
      final teacherId = circle['teacherId']?.toString();
      if (teacherId == null || teacherId.isEmpty) {
        return say(l10n.recitationNoTeacher);
      }
      if (!mounted) return;
      await widget.cubit.submit(
        studentId: _studentId!,
        circleId: _circleId!,
        teacherId: teacherId,
        surahNumber: surah,
        ayahFrom: from,
        ayahTo: to,
        sessionDate: _date.text,
        selfReport: true,
      );
    } on Failure catch (e) {
      say(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return BlocConsumer<CreateMemorizationCubit, CreateMemorizationState>(
      bloc: widget.cubit,
      listenWhen: (before, after) => !before.success && after.success,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.recitationSaved)));
        if (context.canPop()) context.pop();
      },
      builder: (context, state) {
        final ready = !_loading && _loadError == null && _circles.isNotEmpty;
        return LanternPage(
          title: l10n.journeyLogAction,
          bottomBar: ready
              ? LanternSubmitButton(
                  label: l10n.createMemorizationSubmit,
                  busy: state.submitting,
                  onPressed: state.submitting ? null : _submit,
                )
              : null,
          child: _loading
              ? const Padding(
                  padding: EdgeInsets.all(DarbSpace.pageGutter),
                  child: DarbSkeletonList(rows: 4),
                )
              : _loadError != null
              ? DarbMessagePane(
                  icon: Icons.error_outline,
                  title: l10n.loadFailed,
                  body: _loadError,
                  actionLabel: l10n.retry,
                  onAction: _load,
                )
              : _circles.isEmpty
              ? DarbMessagePane(
                  icon: Icons.groups_outlined,
                  title: l10n.journeyNoCircleTitle,
                  body: l10n.journeyNoCircleBody,
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(DarbSpace.pageGutter),
                    children: [
                      Text(
                        l10n.recitationTeacherGrades,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: tokens.muted),
                      ),
                      const SizedBox(height: DarbSpace.md),
                      if (state.errorMessage != null) ...[
                        Text(
                          state.errorMessage!,
                          style: TextStyle(color: tokens.danger),
                        ),
                        const SizedBox(height: DarbSpace.sm),
                      ],
                      if (_circles.length > 1) ...[
                        EntityPickerField(
                          label: l10n.fieldCircle,
                          options: _circles,
                          value: _circleId,
                          onChanged: (o) => setState(() => _circleId = o?.id),
                        ),
                        const SizedBox(height: DarbSpace.sm),
                      ],
                      DarbDateField(
                        controller: _date,
                        label: l10n.fieldSessionDate,
                      ),
                      const SizedBox(height: DarbSpace.sm),
                      SurahPickerField(
                        label: l10n.fieldSurahNumber,
                        value: _surah,
                        onChanged: (surah) => setState(() => _surah = surah),
                      ),
                      const SizedBox(height: DarbSpace.sm),
                      LanternField(
                        controller: _from,
                        label: l10n.fieldAyahFrom,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: DarbSpace.sm),
                      LanternField(
                        controller: _to,
                        label: l10n.fieldAyahTo,
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            ayahAboveSurahError(l10n, _surah, value),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
