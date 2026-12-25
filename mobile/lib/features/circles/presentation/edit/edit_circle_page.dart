import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../circle_days_field.dart';

class EditCirclePage extends StatefulWidget {
  const EditCirclePage({required this.circleId, super.key});

  final String circleId;

  @override
  State<EditCirclePage> createState() => _EditCirclePageState();
}

const _levelValues = [
  'BEGINNER',
  'INTERMEDIATE',
  'ADVANCED',
  'MEMORIZATION',
  'IJAZAH',
];
const _typeValues = ['IN_PERSON', 'ONLINE', 'HYBRID'];
const _statusValues = ['PLANNING', 'ACTIVE', 'PAUSED', 'ENDED'];

String _allowed(List<String> values, String raw, String fallback) {
  return values.contains(raw) ? raw : fallback;
}

class _EditCirclePageState extends State<EditCirclePage> {
  final _name = TextEditingController();
  final _capacity = TextEditingController();
  final _startTime = TextEditingController();
  final _endTime = TextEditingController();
  final _daysOfWeek = TextEditingController();
  final _roomOrLink = TextEditingController();
  final _lateThreshold = TextEditingController();
  final _monthlyFee = TextEditingController();
  String _level = 'BEGINNER';
  String _type = 'IN_PERSON';
  String _status = 'ACTIVE';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    _startTime.dispose();
    _endTime.dispose();
    _daysOfWeek.dispose();
    _roomOrLink.dispose();
    _lateThreshold.dispose();
    _monthlyFee.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final circle =
          await getIt<MutationClient>().getMap('/api/v1/circles/${widget.circleId}');
      _name.text = '${circle['name'] ?? ''}';
      _capacity.text = '${circle['capacity'] ?? ''}';
      _startTime.text = '${circle['startTime'] ?? ''}';
      _endTime.text = '${circle['endTime'] ?? ''}';
      _daysOfWeek.text = '${circle['daysOfWeek'] ?? ''}';
      _roomOrLink.text = '${circle['roomOrLink'] ?? ''}';
      _lateThreshold.text = '${circle['lateThresholdMinutes'] ?? ''}';
      _monthlyFee.text = '${circle['monthlyFee'] ?? ''}';
      _level = _allowed(_levelValues, '${circle['level'] ?? 'BEGINNER'}', 'BEGINNER');
      _type = _allowed(_typeValues, '${circle['type'] ?? 'IN_PERSON'}', 'IN_PERSON');
      _status = _allowed(_statusValues, '${circle['status'] ?? 'ACTIVE'}', 'ACTIVE');
      if (mounted) setState(() => _loading = false);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().put('/api/v1/circles/${widget.circleId}', {
        'name': _name.text.trim(),
        'level': _level,
        'type': _type,
        if (_capacity.text.trim().isNotEmpty)
          'capacity': int.tryParse(_capacity.text.trim()),
        if (_startTime.text.trim().isNotEmpty) 'startTime': _startTime.text.trim(),
        if (_endTime.text.trim().isNotEmpty) 'endTime': _endTime.text.trim(),
        'status': _status,
        if (_daysOfWeek.text.trim().isNotEmpty)
          'daysOfWeek': _daysOfWeek.text.trim(),
        if (_roomOrLink.text.trim().isNotEmpty)
          'roomOrLink': _roomOrLink.text.trim(),
        if (_lateThreshold.text.trim().isNotEmpty)
          'lateThresholdMinutes': int.tryParse(_lateThreshold.text.trim()),
        if (_monthlyFee.text.trim().isNotEmpty)
          'monthlyFee': num.tryParse(_monthlyFee.text.trim()),
      });
      if (!mounted) return;
      if (context.canPop()) context.pop();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.deleteAction,
              style: TextStyle(color: AppThemeTokens.of(dialogContext).danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await getIt<MutationClient>().delete('/api/v1/circles/${widget.circleId}');
      if (!mounted) return;
      context.go('/circles');
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.editCircleTitle,
      bottomBar: _loading
          ? null
          : LanternSubmitButton(
              label: l10n.saveChanges,
              busy: _saving,
              onPressed: _save,
            ),
      child: _loading
          ? Center(child: NuqtaLoader(semanticsLabel: l10n.loadingLabel))
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.lg,
              ),
              children: [
                DarbSectionHeader(title: l10n.sectionIdentity),
                LanternField(controller: _name, label: l10n.fieldCircleName),
                const SizedBox(height: DarbSpace.sm),
                DarbChoiceField<String>(
                  label: l10n.fieldCircleLevel,
                  values: _levelValues,
                  selected: _level,
                  labelOf: (s) => enumLabel(l10n, s),
                  onChanged: (v) => setState(() => _level = v),
                ),
                const SizedBox(height: DarbSpace.sm),
                DarbChoiceField<String>(
                  label: l10n.fieldCircleType,
                  values: _typeValues,
                  selected: _type,
                  labelOf: (s) => enumLabel(l10n, s),
                  onChanged: (v) => setState(() => _type = v),
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionSchedule),
                CircleDaysField(controller: _daysOfWeek),
                const SizedBox(height: DarbSpace.sm),
                _TimePair(
                  start: _startTime,
                  end: _endTime,
                  startLabel: l10n.fieldStartTimeOptional,
                  endLabel: l10n.fieldEndTimeOptional,
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionPlace),
                LanternField(
                  controller: _roomOrLink,
                  label: l10n.fieldRoomOrLinkOptional,
                  requiredField: false,
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(
                  controller: _capacity,
                  label: l10n.fieldCapacityOptional,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(
                  controller: _lateThreshold,
                  label: l10n.fieldLateThresholdOptional,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                DarbChoiceField<String>(
                  label: l10n.fieldCircleStatusOptional,
                  values: _statusValues,
                  selected: _status,
                  requiredField: false,
                  labelOf: (s) => statusLabel(l10n, s),
                  toneOf: toneForStatus,
                  onChanged: (v) => setState(() => _status = v),
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(
                  controller: _monthlyFee,
                  label: l10n.fieldMonthlyFeeOptional,
                  requiredField: false,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: DarbSpace.xl),
                DarbGroup(
                  title: l10n.sectionActions,
                  children: [
                    DarbTile(
                      title: l10n.deleteAction,
                      destructive: true,
                      leading: const DarbIconBadge(
                        icon: Icons.delete_outline,
                        tone: StatusTone.danger,
                      ),
                      onTap: _delete,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _TimePair extends StatelessWidget {
  const _TimePair({
    required this.start,
    required this.end,
    required this.startLabel,
    required this.endLabel,
  });

  final TextEditingController start;
  final TextEditingController end;
  final String startLabel;
  final String endLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < 340 || scale > 1.15;
        final startField = DarbTimeField(
          controller: start,
          label: startLabel,
        );
        final endField = DarbTimeField(
          controller: end,
          label: endLabel,
        );
        if (stacked) {
          return Column(
            children: [
              startField,
              const SizedBox(height: DarbSpace.sm),
              endField,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: startField),
            const SizedBox(width: DarbSpace.sm),
            Expanded(child: endField),
          ],
        );
      },
    );
  }
}
