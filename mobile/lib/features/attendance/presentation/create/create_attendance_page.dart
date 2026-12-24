import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/audit_reason.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lookup_scope.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/lantern_sky_background.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../../workspace/presentation/mosque_context_cubit.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';
import 'create_attendance_cubit.dart';
import 'create_attendance_state.dart';

/// Record attendance form. Cubit is constructor-injected (wired in Task 4).
class CreateAttendancePage extends StatelessWidget {
  const CreateAttendancePage({super.key, required this.cubit});

  final CreateAttendanceCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: const _CreateAttendanceView(),
    );
  }
}

class _CreateAttendanceView extends StatefulWidget {
  const _CreateAttendanceView();

  @override
  State<_CreateAttendanceView> createState() => _CreateAttendanceViewState();
}

class _CreateAttendanceViewState extends State<_CreateAttendanceView> {
  final _formKey = GlobalKey<FormState>();
  String? _enrollmentId;
  String? _circleId;
  String? _mosqueId;
  List<LookupOption> _mosques = const [];
  List<LookupOption> _allEnrollments = const [];
  List<LookupOption> _enrollments = const [];
  List<LookupOption> _circles = const [];
  final _sessionDate = TextEditingController();
  final _scheduledStart = TextEditingController();
  final _actualCheckIn = TextEditingController();
  final _minutesLate = TextEditingController();

  String _status = AttendanceStatus.present;
  String? _absenceReason;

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
      final circles =
          await getIt<LookupRepository>().circles(mosqueId: scopedMosque);
      final enrollments = await getIt<LookupRepository>()
          .enrollments(mosqueId: scopedMosque);
      if (!mounted) return;
      final circleIds = circles.map((circle) => circle.id).toSet();
      final active = enrollments
          .where((item) =>
              (item.extra['status'] ?? item.subtitle ?? 'ACTIVE')
                  .toUpperCase() ==
              'ACTIVE')
          .where((item) {
            final circleId = item.extra['circleId'];
            return circleId != null &&
                circleId.isNotEmpty &&
                circleIds.contains(circleId);
          })
          .toList(growable: false);
      final selected = firstActiveEnrollment(active, circleIds: circleIds);
      setState(() {
        _mosques = mosques;
        _mosqueId = scopedMosque;
        _allEnrollments = active;
        _circles = circles;
        if (selected != null) {
          _enrollmentId = selected.id;
          _circleId = selected.extra['circleId'] ??
              (circles.isEmpty ? null : circles.first.id);
          _enrollments = enrollmentsForCircle(active, _circleId);
          _applyCircleStart(_circleId);
        } else {
          _circleId = circles.isEmpty ? null : circles.first.id;
          _enrollments = enrollmentsForCircle(active, _circleId);
          _enrollmentId =
              _enrollments.isEmpty ? null : _enrollments.first.id;
          _applyCircleStart(_circleId);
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
    _sessionDate.dispose();
    _scheduledStart.dispose();
    _actualCheckIn.dispose();
    _minutesLate.dispose();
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
                child: BlocConsumer<CreateAttendanceCubit, CreateAttendanceState>(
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
                        SnackBar(content: Text(l10n.createAttendanceSuccess)),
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
                              l10n.createAttendanceTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: tokens.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.createAttendanceSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.muted,
                              ),
                            ),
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
                            if (needsMosquePicker(context)) ...[
                              MosqueScopePicker(
                                options: _mosques,
                                value: _mosqueId,
                                onChanged: (o) {
                                  setState(() => _mosqueId = o?.id);
                                  _loadLookups(mosqueId: o?.id);
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            EntityPickerField(
                              label: l10n.fieldEnrollment,
                              options: _enrollments,
                              value: _enrollmentId,
                              onChanged: (o) => setState(() {
                                _enrollmentId = o?.id;
                                final circleId = o?.extra['circleId'];
                                if (circleId != null && circleId.isNotEmpty) {
                                  _circleId = circleId;
                                  _applyCircleStart(circleId);
                                }
                              }),
                            ),
                            const SizedBox(height: 12),
                            EntityPickerField(
                              label: l10n.fieldCircle,
                              options: _circles,
                              value: _circleId,
                              onChanged: (o) => setState(() {
                                _circleId = o?.id;
                                _enrollments = enrollmentsForCircle(
                                  _allEnrollments,
                                  _circleId,
                                );
                                if (_enrollmentId == null ||
                                    _enrollments.every(
                                      (item) => item.id != _enrollmentId,
                                    )) {
                                  _enrollmentId = _enrollments.isEmpty
                                      ? null
                                      : _enrollments.first.id;
                                }
                                _applyCircleStart(o?.id);
                              }),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _sessionDate,
                              decoration: InputDecoration(
                                labelText: l10n.fieldSessionDate,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                              validator: (v) {
                                final err = _required(v, l10n.fieldRequired);
                                if (err != null) return err;
                                return isIsoLocalDate(v!.trim())
                                    ? null
                                    : l10n.fieldSessionDateInvalid;
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _status,
                              decoration: InputDecoration(
                                labelText: l10n.fieldStatus,
                                fillColor: tokens.fieldFill,
                                filled: true,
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
                              controller: _scheduledStart,
                              decoration: InputDecoration(
                                labelText: l10n.fieldScheduledStartOptional,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _actualCheckIn,
                              decoration: InputDecoration(
                                labelText: l10n.fieldActualCheckInOptional,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _minutesLate,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.fieldMinutesLateOptional,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String?>(
                              initialValue: _absenceReason,
                              decoration: InputDecoration(
                                labelText: l10n.fieldAbsenceReasonOptional,
                                fillColor: tokens.fieldFill,
                                filled: true,
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(l10n.fieldNone),
                                ),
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
                                  : Text(l10n.createAttendanceSubmit),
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

  void _applyCircleStart(String? circleId) {
    if (circleId == null) return;
    for (final circle in _circles) {
      if (circle.id == circleId) {
        final start = circle.extra['startTime'];
        if (start != null && start.isNotEmpty && _scheduledStart.text.isEmpty) {
          _scheduledStart.text = start.length >= 5 ? start.substring(0, 5) : start;
        }
        return;
      }
    }
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  Future<void> _submit(BuildContext context) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_enrollmentId == null || _circleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
      );
      return;
    }
    final lateText = _minutesLate.text.trim();
    try {
      final existing = await getIt<MutationClient>().getListAll(
        '/api/v1/attendance/circle/${_circleId!}',
      );
      final sessionDate = _sessionDate.text.trim();
      String? existingId;
      for (final record in existing) {
        final date = '${record['sessionDate'] ?? ''}'.split('T').first;
        if ('${record['enrollmentId'] ?? ''}' == _enrollmentId &&
            date == sessionDate) {
          existingId = '${record['id'] ?? ''}';
          break;
        }
      }
      if (existingId != null && existingId.isNotEmpty) {
        if (!context.mounted) return;
        final ok = await ensureAuditReason(context);
        if (!ok || !context.mounted) return;
        await getIt<MutationClient>().put('/api/v1/attendance/$existingId', {
          'status': _status,
          if (_actualCheckIn.text.trim().isNotEmpty)
            'actualCheckIn': _actualCheckIn.text.trim(),
          if (lateText.isNotEmpty) 'minutesLate': int.tryParse(lateText),
          if (_absenceReason != null) 'absenceReason': _absenceReason,
        });
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).editAttendanceSuccess),
          ),
        );
        if (context.canPop()) context.pop();
        return;
      }
    } on Failure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!context.mounted) return;
    context.read<CreateAttendanceCubit>().submit(
          enrollmentId: _enrollmentId!,
          circleId: _circleId!,
          sessionDate: _sessionDate.text,
          status: _status,
          scheduledStart: _scheduledStart.text,
          actualCheckIn: _actualCheckIn.text,
          minutesLate: lateText.isEmpty ? null : int.tryParse(lateText),
          absenceReason: _absenceReason,
        );
  }
}
