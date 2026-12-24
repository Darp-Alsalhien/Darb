import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/lantern_sky_background.dart';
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
    return BlocProvider.value(
      value: cubit,
      child: const _SubmitExcuseView(),
    );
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
  String? _attendanceLabel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAttendance());
  }

  Future<void> _loadAttendance() async {
    try {
      final attendanceId = context.read<SubmitExcuseCubit>().attendanceId;
      final record =
          await getIt<MutationClient>().getMap('/api/v1/attendance/$attendanceId');
      if (!mounted) return;
      final student = '${record['studentName'] ?? ''}'.trim();
      final date = '${record['sessionDate'] ?? ''}'.split('T').first;
      final parts = [if (student.isNotEmpty) student, if (date.isNotEmpty) date];
      setState(() {
        _attendanceLabel = parts.isEmpty ? null : parts.join(' · ');
        final reason = record['absenceReason']?.toString();
        if (reason != null && AbsenceReason.values.contains(reason)) {
          _absenceReason = reason;
        }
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
    _documentUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: LanternSkyBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: BlocConsumer<SubmitExcuseCubit, SubmitExcuseState>(
                  listenWhen: (p, c) =>
                      (p.errorMessage != c.errorMessage &&
                          c.errorMessage != null) ||
                      (p.success != c.success && c.success),
                  listener: (context, state) {
                    if (state.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.errorMessage!)),
                      );
                    } else if (state.success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.submitExcuseSuccess)),
                      );
                      if (context.canPop()) context.pop();
                    }
                  },
                  builder: (context, state) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(tokens.radius),
                        border: Border.all(color: tokens.surfaceBorder),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.submitExcuseTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: tokens.ink,
                              ),
                            ),
                            if (_attendanceLabel != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                _attendanceLabel!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                            if (state.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                state.errorMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            DropdownButtonFormField<String>(
                              key: ValueKey(_absenceReason),
                              initialValue: _absenceReason,
                              decoration: InputDecoration(
                                labelText: l10n.fieldAbsenceReason,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                              items: AbsenceReason.values
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(absenceReasonLabel(l10n, r)),
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: state.submitting
                                  ? null
                                  : (v) {
                                      if (v == null) return;
                                      setState(() => _absenceReason = v);
                                    },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _documentUrl,
                              decoration: InputDecoration(
                                labelText: l10n.fieldExcuseDocumentUrlOptional,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                              keyboardType: TextInputType.url,
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: tokens.lantern,
                                foregroundColor: tokens.ink,
                              ),
                              onPressed: state.submitting
                                  ? null
                                  : () => _submit(context),
                              child: state.submitting
                                  ? SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: NuqtaLoader(
                                        size: 8,
                                        color: tokens.onLantern,
                                      ),
                                    )
                                  : Text(l10n.submitExcuseSubmit),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<SubmitExcuseCubit>().submit(
          absenceReason: _absenceReason,
          excuseDocumentUrl: _documentUrl.text,
        );
  }
}
