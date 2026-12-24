import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/audit_reason.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';

class CircleRosterPage extends StatefulWidget {
  const CircleRosterPage({super.key, this.initialCircleId});

  final String? initialCircleId;

  @override
  State<CircleRosterPage> createState() => _CircleRosterPageState();
}

class _CircleRosterPageState extends State<CircleRosterPage> {
  List<LookupOption> _mosques = const [];
  List<LookupOption> _circles = const [];
  List<LookupOption> _enrollments = const [];
  String? _mosqueId;
  final Map<String, String> _statusByEnrollment = {};
  final Map<String, String> _existingIdByEnrollment = {};
  String? _circleId;
  late String _sessionDate;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _sessionDate = _today;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCircles());
  }

  String get _today {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadCircles({String? mosqueId}) async {
    try {
      final mosques = needsMosquePicker(context)
          ? await loadMosqueOptions()
          : const <LookupOption>[];
      if (!mounted) return;
      final scopedMosque = mosqueId ??
          currentMosqueId(context) ??
          (needsMosquePicker(context) && mosques.isNotEmpty
              ? mosques.first.id
              : null);
      final circles = await getIt<LookupRepository>().circles(
        mosqueId: scopedMosque,
      );
      if (!mounted) return;
      setState(() {
        _mosques = mosques;
        _mosqueId = scopedMosque;
        _circles = circles;
        final preferred = widget.initialCircleId;
        if (preferred != null &&
            preferred.isNotEmpty &&
            circles.any((c) => c.id == preferred)) {
          _circleId = preferred;
        } else {
          _circleId = circles.isEmpty ? null : circles.first.id;
        }
        _loading = false;
      });
      if (_circleId != null) await _loadRoster(_circleId!);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _loadRoster(String circleId) async {
    try {
      final enrollments =
          await getIt<LookupRepository>().enrollments(circleId: circleId);
      final existing = await getIt<MutationClient>().getListAll(
        '/api/v1/attendance/circle/$circleId',
      );
      if (!mounted) return;
      final sessionDate = _sessionDate;
      final existingByEnrollment = <String, Map<String, dynamic>>{};
      for (final record in existing) {
        final date = '${record['sessionDate'] ?? ''}'.split('T').first;
        final enrollmentId = '${record['enrollmentId'] ?? ''}';
        if (date == sessionDate && enrollmentId.isNotEmpty) {
          existingByEnrollment[enrollmentId] = record;
        }
      }
      setState(() {
        _enrollments = enrollments
            .where(
              (e) =>
                  (e.extra['status'] ?? 'ACTIVE').toUpperCase() == 'ACTIVE',
            )
            .toList(growable: false);
        _existingIdByEnrollment
          ..clear()
          ..addAll({
            for (final entry in existingByEnrollment.entries)
              if ('${entry.value['id'] ?? ''}'.isNotEmpty)
                entry.key: '${entry.value['id']}',
          });
        for (final enrollment in _enrollments) {
          final existingStatus =
              existingByEnrollment[enrollment.id]?['status']?.toString();
          _statusByEnrollment[enrollment.id] =
              (existingStatus != null &&
                      AttendanceStatus.values.contains(existingStatus))
                  ? existingStatus
                  : AttendanceStatus.present;
        }
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    final circleId = _circleId;
    if (circleId == null) return;
    if (!isIsoLocalDate(_sessionDate)) {
      showInvalidDateSnack(context);
      return;
    }
    final needsUpdate = _enrollments.any(
      (enrollment) => _existingIdByEnrollment.containsKey(enrollment.id),
    );
    if (needsUpdate) {
      final ok = await ensureAuditReason(context);
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final date = _sessionDate;
    try {
      String scheduledStart = '16:00';
      for (final circle in _circles) {
        if (circle.id == circleId) {
          final start = circle.extra['startTime'];
          if (start != null && start.isNotEmpty) {
            scheduledStart = start.length >= 5 ? start.substring(0, 5) : start;
          }
        }
      }
      for (final enrollment in _enrollments) {
        final status =
            _statusByEnrollment[enrollment.id] ?? AttendanceStatus.present;
        final existingId = _existingIdByEnrollment[enrollment.id];
        if (existingId != null) {
          await getIt<MutationClient>().put('/api/v1/attendance/$existingId', {
            'status': status,
          });
        } else {
          await getIt<MutationClient>().post('/api/v1/attendance', {
            'enrollmentId': enrollment.id,
            'circleId': circleId,
            'sessionDate': date,
            'status': status,
            'scheduledStart': scheduledStart,
          });
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).createAttendanceSuccess)),
      );
      if (context.canPop()) context.pop();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.circleRosterTitle,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (needsMosquePicker(context)) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value: _mosqueId,
                    onChanged: (o) {
                      setState(() => _mosqueId = o?.id);
                      _loadCircles(mosqueId: o?.id);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                EntityPickerField(
                  label: l10n.fieldCircle,
                  options: _circles,
                  value: _circleId,
                  onChanged: (o) {
                    setState(() => _circleId = o?.id);
                    if (o != null) _loadRoster(o.id);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _sessionDate,
                  decoration: InputDecoration(labelText: l10n.fieldSessionDate),
                  onChanged: (value) {
                    final next = value.trim();
                    if (next.length == 10) {
                      setState(() => _sessionDate = next);
                      final circleId = _circleId;
                      if (circleId != null) _loadRoster(circleId);
                    }
                  },
                ),
                const SizedBox(height: 12),
                for (final enrollment in _enrollments)
                  ListTile(
                    title: Text(enrollment.label),
                    trailing: DropdownButton<String>(
                      value: _statusByEnrollment[enrollment.id],
                      items: AttendanceStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(attendanceStatusLabel(l10n, s)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _statusByEnrollment[enrollment.id] = v);
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                LanternSubmitButton(
                  label: l10n.createAttendanceSubmit,
                  busy: _saving,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}
