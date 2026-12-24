import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_avatar.dart';
import '../../../../core/ui/darb_card.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';
import 'submit_excuse_cubit.dart';
import 'submit_excuse_state.dart';

/// Submit an absence excuse. Cubit is constructor-injected (wired in Task 4).
class SubmitExcusePage extends StatelessWidget {
  const SubmitExcusePage({super.key, required this.cubit});

  final SubmitExcuseCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: cubit, child: const _SubmitExcuseView());
  }
}

class _SubmitExcuseView extends StatefulWidget {
  const _SubmitExcuseView();

  @override
  State<_SubmitExcuseView> createState() => _SubmitExcuseViewState();
}

class _SubmitExcuseViewState extends State<_SubmitExcuseView> {
  final _formKey = GlobalKey<FormState>();
  final _documentUrl = TextEditingController();
  String _absenceReason = AbsenceReason.sick;
  String? _studentName;
  String? _sessionDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAttendance());
  }

  Future<void> _loadAttendance() async {
    try {
      final attendanceId = context.read<SubmitExcuseCubit>().attendanceId;
      final record = await getIt<MutationClient>().getMap(
        '/api/v1/attendance/$attendanceId',
      );
      if (!mounted) return;
      final student = '${record['studentName'] ?? ''}'.trim();
      final date = '${record['sessionDate'] ?? ''}'.split('T').first;
      setState(() {
        _studentName = student.isEmpty ? null : student;
        _sessionDate = date.isEmpty ? null : date;
        final reason = record['absenceReason']?.toString();
        if (reason != null && AbsenceReason.values.contains(reason)) {
          _absenceReason = reason;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void dispose() {
    _documentUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return BlocConsumer<SubmitExcuseCubit, SubmitExcuseState>(
      listenWhen: (p, c) =>
          (p.errorMessage != c.errorMessage && c.errorMessage != null) ||
          (p.success != c.success && c.success),
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        } else if (state.success) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.submitExcuseSuccess)));
          if (context.canPop()) context.pop();
        }
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.submitExcuseTitle,
          bottomBar: LanternSubmitButton(
            label: l10n.submitExcuseSubmit,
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
                if (_studentName != null)
                  DarbCard(
                    child: Row(
                      children: [
                        DarbAvatar(name: _studentName!, size: 48),
                        const SizedBox(width: DarbSpace.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _studentName!,
                                style: theme.textTheme.titleLarge,
                              ),
                              if (_sessionDate != null) ...[
                                const SizedBox(height: DarbSpace.xxs),
                                Text(
                                  _displayDate(context, _sessionDate!),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: tokens.muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: DarbSpace.md),
                Text(
                  l10n.excuseSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.muted,
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: DarbSpace.sm),
                  Text(
                    state.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.danger,
                    ),
                  ),
                ],
                const SizedBox(height: DarbSpace.lg),
                DarbChoiceField<String>(
                  label: l10n.fieldAbsenceReason,
                  values: AbsenceReason.values,
                  labelOf: (r) => absenceReasonLabel(l10n, r),
                  selected: _absenceReason,
                  enabled: !state.submitting,
                  onChanged: (v) => setState(() => _absenceReason = v),
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                const SizedBox(height: DarbSpace.xs),
                LanternField(
                  controller: _documentUrl,
                  label: l10n.fieldExcuseDocumentUrlOptional,
                  requiredField: false,
                  keyboardType: TextInputType.url,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _displayDate(BuildContext context, String raw) {
    final parsed = parseIsoDate(raw);
    if (parsed == null) return raw;
    return DateFormat.yMMMMd(Localizations.localeOf(context).toString())
        .format(parsed);
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<SubmitExcuseCubit>().submit(
      absenceReason: _absenceReason,
      excuseDocumentUrl: _documentUrl.text,
    );
  }
}
