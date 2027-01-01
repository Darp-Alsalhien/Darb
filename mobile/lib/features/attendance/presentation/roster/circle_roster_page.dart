import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/audit_reason.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/ui/darb_avatar.dart';
import '../../../../core/ui/darb_feedback.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/session/auth_session_cubit.dart';
import '../../../auth/presentation/session/auth_session_state.dart';
import '../../../circles/presentation/circle_days.dart';
import '../../../family/domain/attention.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../../staff/data/staff_repository.dart';
import '../../../staff/presentation/staff_widgets.dart';
import '../../domain/entities/attendance_create_input.dart';
import '../attendance_labels.dart';
import 'roster_circle_picker.dart';
import 'roster_status_bar.dart';

class CircleRosterPage extends StatefulWidget {
  const CircleRosterPage({super.key, this.initialCircleId});

  final String? initialCircleId;

  static _CircleRosterPageState? _open;

  /// The route's `onExit`: false keeps the roster with its unsaved marks. A
  /// route guard, because the tabs leave without popping.
  static Future<bool> confirmLeave() async => await _open?._mayLeave() ?? true;

  @override
  State<CircleRosterPage> createState() => _CircleRosterPageState();
}

enum _RowState { saving, failed }

class _CircleRosterPageState extends State<CircleRosterPage> {
  late final _staff = StaffRepository(getIt<MutationClient>());
  List<LookupOption> _mosques = const [];
  List<LookupOption> _circles = const [];
  List<LookupOption> _enrollments = const [];
  String? _mosqueId;
  String? _circleId;

  /// Saved records of the chosen date, by enrollment.
  Map<String, RosterRecord> _records = {};

  /// Marks not yet saved, by enrollment.
  final Map<String, String> _drafts = {};
  Map<String, String>? _beforeAll;
  final Map<String, _RowState> _rows = {};
  late String _sessionDate;
  late final TextEditingController _sessionDateController;
  bool _loading = true;
  bool _loadingRoster = false;
  bool _rosterFailed = false;
  bool _saving = false;
  String? _loadError;

  /// The outcome of the last save, shown above the save button. A snack bar
  /// would cover the button just when it is needed again.
  String? _outcome;
  bool _outcomeFailed = false;

  /// Only the answer to the newest roster request is shown.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    CircleRosterPage._open = this;
    _sessionDate = isoDay(staffClock());
    _sessionDateController = TextEditingController(text: _sessionDate);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCircles());
  }

  @override
  void dispose() {
    if (CircleRosterPage._open == this) CircleRosterPage._open = null;
    _sessionDateController.dispose();
    super.dispose();
  }

  String? _status(String enrollmentId) =>
      _drafts[enrollmentId] ?? _records[enrollmentId]?.status;

  bool _changed(String enrollmentId) {
    final draft = _drafts[enrollmentId];
    return draft != null && draft != _records[enrollmentId]?.status;
  }

  List<LookupOption> get _unsaved => [
    for (final e in _enrollments)
      if (_changed(e.id)) e,
  ];

  Future<bool> _mayLeave() async {
    final count = _unsaved.length;
    final signedIn =
        mounted &&
        context.read<AuthSessionCubit>().state.mapOrNull(
              authenticated: (_) => true,
            ) ==
            true;
    if (count == 0 || !signedIn) return true;
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.staffLeaveTitle),
        content: Text(l10n.staffLeaveBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.staffStay),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.staffDiscard),
          ),
        ],
      ),
    );
    if (leave == true) _drafts.clear();
    return leave == true;
  }

  Future<void> _loadCircles({String? mosqueId}) async {
    try {
      final mosques = needsMosquePicker(context)
          ? await loadMosqueOptions()
          : const <LookupOption>[];
      if (!mounted) return;
      final scopedMosque =
          mosqueId ??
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
        _loadError = null;
        final preferred = widget.initialCircleId;
        if (preferred != null && circles.any((c) => c.id == preferred)) {
          _circleId = preferred;
        } else {
          _circleId = circles.isEmpty ? null : circles.first.id;
        }
        _enrollments = const [];
        _loading = false;
      });
      if (_circleId != null) await _loadRoster();
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = e.message;
      });
    }
  }

  /// Another circle or date: nothing of the previous one is kept.
  Future<void> _loadRoster() async {
    final circleId = _circleId;
    if (circleId == null) return;
    final request = ++_request;
    final date = _sessionDate;
    setState(() {
      _loadingRoster = true;
      _rosterFailed = false;
      _drafts.clear();
      _rows.clear();
      _beforeAll = null;
      _outcome = null;
    });
    try {
      final results = await Future.wait([
        getIt<LookupRepository>().enrollments(circleId: circleId),
        _recordsFor(circleId, date),
      ]);
      if (!mounted || request != _request) return;
      setState(() {
        _enrollments = (results[0] as List<LookupOption>)
            .where(
              (e) => (e.extra['status'] ?? 'ACTIVE').toUpperCase() == 'ACTIVE',
            )
            .toList(growable: false);
        _records = results[1] as Map<String, RosterRecord>;
        _loadingRoster = false;
      });
    } on Failure {
      if (!mounted || request != _request) return;
      // Without the saved records a save could record a session twice.
      setState(() {
        _loadingRoster = false;
        _rosterFailed = true;
      });
    }
  }

  Future<Map<String, RosterRecord>> _recordsFor(
    String circleId,
    String date,
  ) async => {
    for (final record in await _staff.allAttendance(circleId))
      if (record.date == date) record.enrollmentId: record,
  };

  Future<void> _refresh() async {
    if (_loadError != null || _circleId == null) {
      return _loadCircles(mosqueId: _mosqueId);
    }
    if (await _mayLeave()) await _loadRoster();
  }

  void _mark(String enrollmentId, String status) {
    if (_saving) return;
    setState(() {
      _drafts[enrollmentId] = status;
      _rows.remove(enrollmentId);
      _outcome = null;
    });
  }

  void _markAllPresent() {
    setState(() {
      _outcome = null;
      _beforeAll = {..._drafts};
      _rows.clear();
      for (final e in _enrollments) {
        // A family's excuse stays until someone decides on that row.
        if (_records[e.id]?.excusedByFamily ?? false) continue;
        _drafts[e.id] = AttendanceStatus.present;
      }
    });
  }

  void _undo() {
    final before = _beforeAll;
    if (before == null) return;
    setState(() {
      _drafts
        ..clear()
        ..addAll(before);
      _beforeAll = null;
    });
  }

  String get _scheduledStart {
    for (final circle in _circles) {
      final start = circle.extra['startTime'];
      if (circle.id == _circleId && start != null && start.isNotEmpty) {
        return start.length >= 5 ? start.substring(0, 5) : start;
      }
    }
    return '16:00';
  }

  /// Saves one row and shows the outcome on it.
  Future<bool> _saveRow(
    String enrollmentId,
    String status,
    String? auditReason,
  ) async {
    final record = _records[enrollmentId];
    setState(() => _rows[enrollmentId] = _RowState.saving);
    try {
      final client = getIt<MutationClient>();
      var id = record?.id ?? '';
      if (record != null) {
        await client.put('/api/v1/attendance/${record.id}', {
          'status': status,
        }, auditReason);
      } else {
        final created = await client.post('/api/v1/attendance', {
          'enrollmentId': enrollmentId,
          'circleId': _circleId,
          'sessionDate': _sessionDate,
          'status': status,
          'scheduledStart': _scheduledStart,
        });
        id = '${created?['id'] ?? ''}';
      }
      if (!mounted) return false;
      setState(() {
        _records[enrollmentId] = RosterRecord(
          id: id,
          enrollmentId: enrollmentId,
          date: _sessionDate,
          status: status,
          absenceReason: record?.absenceReason ?? '',
          documentUrl: record?.documentUrl ?? '',
        );
        _drafts.remove(enrollmentId);
        _rows.remove(enrollmentId);
      });
      return true;
    } on Failure {
      if (!mounted) return false;
      setState(() => _rows[enrollmentId] = _RowState.failed);
      return false;
    }
  }

  void _say(String message, {bool failed = false}) {
    setState(() {
      _outcome = message;
      _outcomeFailed = failed;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!isIsoLocalDate(_sessionDate)) {
      showInvalidDateSnack(context);
      return;
    }
    final unsaved = {for (final e in _unsaved) e.id: _drafts[e.id]!};
    if (unsaved.isEmpty) return;
    String? auditReason;
    // Changing a saved record is logged: one question for the whole save.
    if (unsaved.keys.any(_records.containsKey)) {
      final audit = await askAuditReason(context);
      if (audit == null || !mounted) return;
      auditReason = audit.reason;
    }
    setState(() {
      _saving = true;
      _beforeAll = null;
      _outcome = null;
    });
    var failed = 0;
    for (final row in unsaved.entries) {
      if (!await _saveRow(row.key, row.value, auditReason)) failed++;
      if (!mounted) return;
    }
    if (failed > 0) {
      // A row may have arrived although its answer did not: read again.
      try {
        final records = await _recordsFor(_circleId!, _sessionDate);
        if (!mounted) return;
        setState(() {
          _records = records;
          for (final id in _rows.keys.toList()) {
            if (!_changed(id)) _rows.remove(id);
          }
        });
      } on Failure {
        // The rows stay marked for another try.
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    _say(
      failed == 0
          ? l10n.staffSavedCount(unsaved.length)
          : l10n.staffFailedCount(failed),
      failed: failed > 0,
    );
  }

  Future<void> _confirmExcuse(String enrollmentId) async {
    final audit = await askAuditReason(context);
    if (audit == null || !mounted) return;
    setState(() => _saving = true);
    final ok = await _saveRow(
      enrollmentId,
      AttendanceStatus.excused,
      audit.reason,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    _say(
      ok ? l10n.staffExcuseConfirmed : l10n.staffFailedCount(1),
      failed: !ok,
    );
  }

  /// True when the circle names its days and the date is not one of them.
  bool get _offDay {
    final date = DateTime.tryParse(_sessionDate);
    if (date == null || _records.isNotEmpty) return false;
    for (final circle in _circles) {
      if (circle.id != _circleId) continue;
      final days = parseCircleDays(circle.extra['daysOfWeek'] ?? '');
      return days != null &&
          days.isNotEmpty &&
          !days.contains(kCircleDayCodes[date.weekday % 7]);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final unsaved = _unsaved.length;
    final ready = !_loading && _loadError == null;
    final showSave =
        ready && !_loadingRoster && !_rosterFailed && _enrollments.isNotEmpty;
    final marked = _enrollments.where((e) => _status(e.id) != null).length;
    final present = _enrollments
        .where((e) => _status(e.id) == AttendanceStatus.present)
        .length;
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: tokens.muted);

    return LanternPage(
      title: l10n.circleRosterTitle,
      bottomBar: showSave
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_outcome != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _outcome!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _outcomeFailed ? tokens.danger : tokens.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: DarbSpace.xs),
                ],
                LanternSubmitButton(
                  label: l10n.staffSaveCount(unsaved),
                  busy: _saving,
                  onPressed: unsaved == 0 ? null : _save,
                ),
              ],
            )
          : null,
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(DarbSpace.pageGutter),
              child: DarbSkeletonList(rows: 6),
            )
          : _loadError != null
          ? DarbMessagePane(
              icon: Icons.error_outline,
              title: _loadError!,
              actionLabel: l10n.retry,
              onAction: () {
                setState(() {
                  _loading = true;
                  _loadError = null;
                });
                _loadCircles(mosqueId: _mosqueId);
              },
            )
          : _circles.isEmpty
          ? DarbMessagePane(
              icon: Icons.groups_outlined,
              title: l10n.rosterNoCircleTitle,
              body: l10n.rosterNoCircleHint,
            )
          : RefreshIndicator(
              color: tokens.lantern,
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsetsDirectional.fromSTEB(
                  DarbSpace.pageGutter,
                  DarbSpace.xs,
                  DarbSpace.pageGutter,
                  DarbSpace.md,
                ),
                children: [
                  if (needsMosquePicker(context)) ...[
                    MosqueScopePicker(
                      options: _mosques,
                      value: _mosqueId,
                      onChanged: (o) async {
                        if (_saving || !await _mayLeave()) return;
                        setState(() {
                          _mosqueId = o?.id;
                          _loading = true;
                        });
                        await _loadCircles(mosqueId: o?.id);
                      },
                    ),
                    const SizedBox(height: DarbSpace.sm),
                  ],
                  RosterCirclePicker(
                    options: _circles,
                    value: _circleId,
                    onChanged: (o) async {
                      if (o == null || o.id == _circleId) return;
                      if (_saving || !await _mayLeave()) return;
                      setState(() => _circleId = o.id);
                      await _loadRoster();
                    },
                  ),
                  const SizedBox(height: DarbSpace.sm),
                  DarbDateField(
                    controller: _sessionDateController,
                    label: l10n.fieldSessionDate,
                    onChanged: (value) async {
                      final next = value.trim();
                      if (next.length != 10 || next == _sessionDate) return;
                      if (_saving || !await _mayLeave()) {
                        _sessionDateController.text = _sessionDate;
                        return;
                      }
                      setState(() => _sessionDate = next);
                      await _loadRoster();
                    },
                  ),
                  const SizedBox(height: DarbSpace.sm),
                  if (_loadingRoster)
                    const DarbSkeletonList(rows: 4)
                  else if (_rosterFailed)
                    DarbMessagePane(
                      icon: Icons.error_outline,
                      title: l10n.loadFailed,
                      actionLabel: l10n.retry,
                      onAction: _loadRoster,
                    )
                  else if (_enrollments.isEmpty)
                    DarbMessagePane(
                      icon: Icons.groups_outlined,
                      title: l10n.rosterEmptyTitle,
                      body: l10n.rosterEmptyHint,
                    )
                  else ...[
                    if (_offDay) ...[
                      Text(l10n.staffNoSessionDay, style: muted),
                      const SizedBox(height: DarbSpace.sm),
                    ],
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: DarbSpace.xs,
                      runSpacing: DarbSpace.xs,
                      children: [
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: _saving ? null : _markAllPresent,
                          icon: const Icon(Icons.done_all),
                          label: Text(l10n.staffAllPresent),
                        ),
                        if (_beforeAll != null)
                          TextButton.icon(
                            onPressed: _undo,
                            icon: const Icon(Icons.undo),
                            label: Text(l10n.staffUndo),
                          ),
                      ],
                    ),
                    const SizedBox(height: DarbSpace.xs),
                    Text(
                      '${l10n.staffRosterMarked(marked, _enrollments.length)} · '
                      '${l10n.rosterPresentCount(present, _enrollments.length)}',
                      style: muted,
                    ),
                    const SizedBox(height: DarbSpace.sm),
                    DarbGroup(
                      children: [
                        for (final enrollment in _enrollments)
                          _RosterStudentRow(
                            key: ValueKey('roster-row-${enrollment.id}'),
                            enrollment: enrollment,
                            status: _status(enrollment.id),
                            record: _records[enrollment.id],
                            state: _rows[enrollment.id],
                            changed: _changed(enrollment.id),
                            busy: _saving,
                            onChanged: (status) => _mark(enrollment.id, status),
                            onConfirmExcuse: () =>
                                _confirmExcuse(enrollment.id),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _RosterStudentRow extends StatelessWidget {
  const _RosterStudentRow({
    required this.enrollment,
    required this.status,
    required this.record,
    required this.state,
    required this.changed,
    required this.busy,
    required this.onChanged,
    required this.onConfirmExcuse,
    super.key,
  });

  final LookupOption enrollment;
  final String? status;
  final RosterRecord? record;
  final _RowState? state;
  final bool changed;
  final bool busy;
  final ValueChanged<String> onChanged;
  final VoidCallback onConfirmExcuse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    final name = rosterStudentName(enrollment);
    final selected = status;
    final (note, icon, color) = switch (state) {
      _RowState.saving => (l10n.staffRowSaving, Icons.schedule, tokens.muted),
      _RowState.failed => (
        l10n.staffRowFailed,
        Icons.error_outline,
        tokens.danger,
      ),
      null when changed => (
        l10n.staffRowUnsaved,
        Icons.edit_outlined,
        tokens.ink,
      ),
      null when record != null => (
        l10n.staffRowSaved,
        Icons.check_circle,
        tokens.success,
      ),
      null => (l10n.staffRowUnmarked, Icons.circle_outlined, tokens.muted),
    };
    final excuse = record;
    final link = excuse?.documentUrl ?? '';
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DarbSpace.sm,
        DarbSpace.xs,
        DarbSpace.sm,
        DarbSpace.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DarbAvatar(name: name, size: 32),
              const SizedBox(width: DarbSpace.sm),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    name,
                    style: text.titleSmall?.copyWith(color: tokens.ink),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DarbSpace.xxs),
          Semantics(
            label: '$name: $note',
            excludeSemantics: true,
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: DarbSpace.xxs),
                Expanded(
                  child: Text(
                    note,
                    style: text.bodySmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DarbSpace.xs),
          RosterStatusBar(
            enrollmentId: enrollment.id,
            studentName: name,
            selected: selected ?? '',
            onChanged: onChanged,
          ),
          if (excuse != null && excuse.excusedByFamily) ...[
            const SizedBox(height: DarbSpace.xs),
            Container(
              padding: const EdgeInsets.all(DarbSpace.sm),
              decoration: BoxDecoration(
                color: tokens.sunken,
                borderRadius: BorderRadius.circular(DarbRadius.control),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.staffExcuseSent, style: text.titleSmall),
                  if (excuse.absenceReason.isNotEmpty)
                    Text(absenceReasonLabel(l10n, excuse.absenceReason)),
                  // Family input: shown as text, never opened.
                  if (link.startsWith('http://') || link.startsWith('https://'))
                    SelectableText(
                      link,
                      textDirection: TextDirection.ltr,
                      style: text.bodySmall,
                    ),
                  const SizedBox(height: DarbSpace.xs),
                  FilledButton(
                    onPressed: busy ? null : onConfirmExcuse,
                    // Narrow sides, so that a long word is not cut in two.
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DarbSpace.xs,
                        vertical: DarbSpace.xs,
                      ),
                    ),
                    child: Text(l10n.staffExcuseConfirm),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
