import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/memorization_session.dart';
import 'edit_memorization_cubit.dart';

class EditMemorizationPage extends StatelessWidget {
  const EditMemorizationPage({required this.cubit, super.key});

  final EditMemorizationCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: const _EditMemorizationView(),
    );
  }
}

class _EditMemorizationView extends StatefulWidget {
  const _EditMemorizationView();

  @override
  State<_EditMemorizationView> createState() => _EditMemorizationViewState();
}

class _EditMemorizationViewState extends State<_EditMemorizationView> {
  final _tajweedScore = TextEditingController();
  final _teacherNotes = TextEditingController();
  final _audioUrl = TextEditingController();
  RecitationGrade? _grade;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final sessionId = context.read<EditMemorizationCubit>().sessionId;
      final record = await getIt<MutationClient>().getMap(
        '/api/v1/memorization/$sessionId',
      );
      if (!mounted) return;
      final gradeValue = record['grade']?.toString();
      setState(() {
        _grade = RecitationGrade.tryParse(gradeValue);
        _tajweedScore.text = '${record['tajweedScore'] ?? ''}';
        _teacherNotes.text = '${record['teacherNotes'] ?? ''}';
        _audioUrl.text = '${record['audioUrl'] ?? ''}';
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  void dispose() {
    _tajweedScore.dispose();
    _teacherNotes.dispose();
    _audioUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return BlocConsumer<EditMemorizationCubit, EditMemorizationState>(
      listenWhen: (p, c) => !p.success && c.success,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.editMemorizationSuccess)));
        if (context.canPop()) context.pop();
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.editMemorizationTitle,
          bottomBar: _loading
              ? null
              : LanternSubmitButton(
                  label: l10n.editMemorizationSubmit,
                  busy: state.submitting,
                  onPressed: state.submitting
                      ? null
                      : () {
                          final scoreText = _tajweedScore.text.trim();
                          context.read<EditMemorizationCubit>().submit(
                            grade: _grade,
                            tajweedScore: scoreText.isEmpty
                                ? null
                                : int.tryParse(scoreText),
                            teacherNotes: _teacherNotes.text,
                            audioUrl: _audioUrl.text,
                          );
                        },
                ),
          child: _loading
              ? const Center(child: NuqtaLoader())
              : ListView(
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
                        style: TextStyle(color: tokens.danger),
                      ),
                      const SizedBox(height: DarbSpace.sm),
                    ],
                    DarbChoiceField<RecitationGrade?>(
                      label: l10n.fieldGradeOptional,
                      values: [null, ...RecitationGrade.values],
                      labelOf: (g) => g == null
                          ? l10n.fieldNone
                          : enumLabel(l10n, g.apiValue),
                      selected: _grade,
                      requiredField: false,
                      enabled: !state.submitting,
                      toneOf: (g) =>
                          g == null ? null : toneForStatus(g.apiValue),
                      onChanged: (v) => setState(() => _grade = v),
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
                    const SizedBox(height: DarbSpace.sm),
                    LanternField(
                      controller: _audioUrl,
                      label: l10n.fieldAudioUrlOptional,
                      requiredField: false,
                      keyboardType: TextInputType.url,
                    ),
                  ],
                ),
        );
      },
    );
  }
}
