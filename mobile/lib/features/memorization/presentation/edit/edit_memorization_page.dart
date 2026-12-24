import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_mark.dart';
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
      final record =
          await getIt<MutationClient>().getMap('/api/v1/memorization/$sessionId');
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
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

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.editMemorizationTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: BlocConsumer<EditMemorizationCubit, EditMemorizationState>(
        listenWhen: (p, c) => !p.success && c.success,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.editMemorizationSuccess)),
          );
          if (context.canPop()) context.pop();
        },
        builder: (context, state) {
          if (_loading) {
            return const Center(child: NuqtaLoader());
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (state.errorMessage != null) ...[
                Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              DropdownButtonFormField<RecitationGrade?>(
                key: ValueKey(_grade),
                initialValue: _grade,
                decoration: InputDecoration(
                  labelText: l10n.fieldGradeOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.fieldNone)),
                  ...RecitationGrade.values.map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(enumLabel(l10n, g.apiValue)),
                    ),
                  ),
                ],
                onChanged: state.submitting
                    ? null
                    : (v) => setState(() => _grade = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tajweedScore,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.fieldTajweedOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _teacherNotes,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.fieldTeacherNotesOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _audioUrl,
                decoration: InputDecoration(
                  labelText: l10n.fieldAudioUrlOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: tokens.lantern,
                  foregroundColor: tokens.ink,
                ),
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
                child: state.submitting
                    ? SizedBox(
                        height: 22,
                        width: 22,
                        child: NuqtaLoader(
                          size: 8,
                          color: tokens.onLantern,
                        ),
                      )
                    : Text(l10n.editMemorizationSubmit),
              ),
            ],
          );
        },
      ),
    );
  }
}
