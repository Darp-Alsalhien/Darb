import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/mutation_client.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/form_guards.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../l10n/app_localizations.dart';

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
            child: Text(l10n.deleteAction),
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
      child: _loading
          ? const Center(child: NuqtaLoader())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                LanternField(controller: _name, label: l10n.fieldCircleName),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _level,
                  decoration: InputDecoration(labelText: l10n.fieldCircleLevel),
                  items: _levelValues
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(enumLabel(l10n, s)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _level = v ?? _level),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: InputDecoration(labelText: l10n.fieldCircleType),
                  items: _typeValues
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(enumLabel(l10n, s)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _type = v ?? _type),
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _capacity,
                  label: l10n.fieldCapacityOptional,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _startTime,
                  label: l10n.fieldStartTimeOptional,
                  requiredField: false,
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _endTime,
                  label: l10n.fieldEndTimeOptional,
                  requiredField: false,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration:
                      InputDecoration(labelText: l10n.fieldCircleStatusOptional),
                  items: _statusValues
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(enumLabel(l10n, s)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _daysOfWeek,
                  label: l10n.fieldDaysOfWeekOptional,
                  requiredField: false,
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _roomOrLink,
                  label: l10n.fieldRoomOrLinkOptional,
                  requiredField: false,
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _lateThreshold,
                  label: l10n.fieldLateThresholdOptional,
                  requiredField: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                LanternField(
                  controller: _monthlyFee,
                  label: l10n.fieldMonthlyFeeOptional,
                  requiredField: false,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 20),
                LanternSubmitButton(
                  label: l10n.saveChanges,
                  busy: _saving,
                  onPressed: _save,
                ),
                TextButton(
                  onPressed: _delete,
                  child: Text(l10n.deleteAction),
                ),
              ],
            ),
    );
  }
}
