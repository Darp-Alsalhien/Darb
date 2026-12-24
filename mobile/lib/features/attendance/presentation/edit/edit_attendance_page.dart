import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/audit_reason.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';
import 'edit_attendance_cubit.dart';

class EditAttendancePage extends StatelessWidget {
  const EditAttendancePage({required this.cubit, super.key});

  final EditAttendanceCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: const _EditAttendanceView(),
    );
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
      final record =
          await getIt<MutationClient>().getMap('/api/v1/attendance/$attendanceId');
      if (!mounted) return;
      setState(() {
        final status = '${record['status'] ?? AttendanceStatus.present}';
        _status = AttendanceStatus.values.contains(status)
            ? status
            : AttendanceStatus.present;
        _actualCheckIn.text = '${record['actualCheckIn'] ?? ''}';
        _minutesLate.text = '${record['minutesLate'] ?? ''}';
        final reason = record['absenceReason']?.toString();
        _absenceReason = (reason != null &&
                reason.isNotEmpty &&
                AbsenceReason.values.contains(reason))
            ? reason
            : null;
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
    _actualCheckIn.dispose();
    _minutesLate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.editAttendanceTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: BlocConsumer<EditAttendanceCubit, EditAttendanceState>(
        listenWhen: (p, c) => !p.success && c.success,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.editAttendanceSuccess)),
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
              DropdownButtonFormField<String>(
                key: ValueKey(_status),
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: l10n.fieldStatus,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
                items: AttendanceStatus.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(attendanceStatusLabel(l10n, s)),
                      ),
                    )
                    .toList(growable: false),
                onChanged: state.submitting
                    ? null
                    : (v) {
                        if (v == null) return;
                        setState(() => _status = v);
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _actualCheckIn,
                decoration: InputDecoration(
                  labelText: l10n.fieldActualCheckInOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutesLate,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.fieldMinutesLateOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                key: ValueKey(_absenceReason),
                initialValue: _absenceReason,
                decoration: InputDecoration(
                  labelText: l10n.fieldAbsenceReasonOptional,
                  filled: true,
                  fillColor: tokens.fieldFill,
                ),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.fieldNone)),
                  ...AbsenceReason.values.map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(absenceReasonLabel(l10n, r)),
                    ),
                  ),
                ],
                onChanged: state.submitting
                    ? null
                    : (v) => setState(() => _absenceReason = v),
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: tokens.lantern,
                  foregroundColor: tokens.ink,
                ),
                onPressed: state.submitting
                    ? null
                    : () async {
                        final ok = await ensureAuditReason(context);
                        if (!ok || !context.mounted) return;
                        final lateText = _minutesLate.text.trim();
                        context.read<EditAttendanceCubit>().submit(
                              status: _status,
                              actualCheckIn: _actualCheckIn.text,
                              minutesLate: lateText.isEmpty
                                  ? null
                                  : int.tryParse(lateText),
                              absenceReason: _absenceReason,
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
                    : Text(l10n.editAttendanceSubmit),
              ),
            ],
          );
        },
      ),
    );
  }
}
