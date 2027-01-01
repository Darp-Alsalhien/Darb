import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/audit_reason.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';
import 'edit_attendance_cubit.dart';

class EditAttendancePage extends StatelessWidget {
  const EditAttendancePage({required this.cubit, super.key});

  final EditAttendanceCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: cubit, child: const _EditAttendanceView());
  }
}

class _EditAttendanceView extends StatefulWidget {
  const _EditAttendanceView();

  @override
  State<_EditAttendanceView> createState() => _EditAttendanceViewState();
}

class _EditAttendanceViewState extends State<_EditAttendanceView> {
  final _actualCheckIn = TextEditingController();
  final _minutesLate = TextEditingController();
  String _status = AttendanceStatus.present;
  String? _absenceReason;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final attendanceId = context.read<EditAttendanceCubit>().attendanceId;
      final record = await getIt<MutationClient>().getMap(
        '/api/v1/attendance/$attendanceId',
      );
      if (!mounted) return;
      setState(() {
        final status = '${record['status'] ?? AttendanceStatus.present}';
        _status = AttendanceStatus.values.contains(status)
            ? status
            : AttendanceStatus.present;
        final checkIn = '${record['actualCheckIn'] ?? ''}';
        final parsed = parseIsoTime(checkIn);
        _actualCheckIn.text = parsed == null ? checkIn : formatIsoTime(parsed);
        _minutesLate.text = '${record['minutesLate'] ?? ''}';
        final reason = record['absenceReason']?.toString();
        _absenceReason =
            (reason != null &&
                reason.isNotEmpty &&
                AbsenceReason.values.contains(reason))
            ? reason
            : null;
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
    _actualCheckIn.dispose();
    _minutesLate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return BlocConsumer<EditAttendanceCubit, EditAttendanceState>(
      listenWhen: (p, c) => !p.success && c.success,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.editAttendanceSuccess)));
        if (context.canPop()) context.pop();
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.editAttendanceTitle,
          bottomBar: _loading
              ? null
              : LanternSubmitButton(
                  label: l10n.editAttendanceSubmit,
                  busy: state.submitting,
                  onPressed: state.submitting
                      ? null
                      : () async {
                          final audit = await askAuditReason(context);
                          if (audit == null || !context.mounted) return;
                          final lateText = _minutesLate.text.trim();
                          context.read<EditAttendanceCubit>().submit(
                            status: _status,
                            actualCheckIn: _actualCheckIn.text,
                            minutesLate: lateText.isEmpty
                                ? null
                                : int.tryParse(lateText),
                            absenceReason: _absenceReason,
                            auditReason: audit.reason,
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
                    DarbChoiceField<String>(
                      label: l10n.fieldStatus,
                      values: AttendanceStatus.values,
                      labelOf: (s) => attendanceStatusLabel(l10n, s),
                      selected: _status,
                      enabled: !state.submitting,
                      toneOf: attendanceStatusTone,
                      onChanged: (v) => setState(() => _status = v),
                    ),
                    const SizedBox(height: DarbSpace.lg),
                    DarbSectionHeader(title: l10n.sectionOptional),
                    DarbTimeField(
                      controller: _actualCheckIn,
                      label: l10n.fieldActualCheckInOptional,
                    ),
                    const SizedBox(height: DarbSpace.sm),
                    LanternField(
                      controller: _minutesLate,
                      label: l10n.fieldMinutesLateOptional,
                      requiredField: false,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: DarbSpace.sm),
                    DarbChoiceField<String?>(
                      label: l10n.fieldAbsenceReasonOptional,
                      values: [null, ...AbsenceReason.values],
                      labelOf: (r) => r == null
                          ? l10n.fieldNone
                          : absenceReasonLabel(l10n, r),
                      selected: _absenceReason,
                      requiredField: false,
                      enabled: !state.submitting,
                      onChanged: (v) => setState(() => _absenceReason = v),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
