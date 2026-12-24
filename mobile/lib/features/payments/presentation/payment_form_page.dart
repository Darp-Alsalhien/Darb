import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
class PaymentFormPage extends StatefulWidget {
  const PaymentFormPage({this.paymentId, super.key});

  final String? paymentId;

  @override
  State<PaymentFormPage> createState() => _PaymentFormPageState();
}

class _PaymentFormPageState extends State<PaymentFormPage> {
  final _amount = TextEditingController();
  final _dueDate = TextEditingController();
  final _amountPaid = TextEditingController();
  final _notes = TextEditingController();
  List<LookupOption> _students = const [];
  List<LookupOption> _circles = const [];
  List<LookupOption> _mosques = const [];
  String? _studentId;
  String? _circleId;
  String? _mosqueId;
  String _status = 'PENDING';
  String _method = 'CASH';
  String _cycle = 'MONTHLY';
  bool _loading = true;
  bool _saving = false;

  bool get _editing => widget.paymentId != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dueDate.text =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    _dueDate.dispose();
    _amountPaid.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final mosques = await loadMosqueOptions();
      if (!mounted) return;
      final mosqueId = currentMosqueId(context) ??
          (mosques.isEmpty ? null : mosques.first.id);
      final students =
          await getIt<LookupRepository>().students(mosqueId: mosqueId);
      final circles =
          await getIt<LookupRepository>().circles(mosqueId: mosqueId);
      if (_editing) {
        final payment = await getIt<MutationClient>()
            .getMap('/api/v1/payments/${widget.paymentId}');
        _amount.text = '${payment['amount'] ?? ''}';
        _dueDate.text = '${payment['dueDate'] ?? _dueDate.text}';
        _amountPaid.text = '${payment['amountPaid'] ?? ''}';
        _notes.text = '${payment['notes'] ?? ''}';
        _studentId = payment['studentId']?.toString();
        _circleId = payment['circleId']?.toString();
        _status = '${payment['status'] ?? 'PENDING'}';
        _method = '${payment['method'] ?? 'CASH'}';
        _cycle = '${payment['cycle'] ?? 'MONTHLY'}';
      }
      if (!mounted) return;
      setState(() {
        _students = students;
        _circles = circles;
        _mosques = mosques;
        _studentId ??= students.isEmpty ? null : students.first.id;
        _circleId ??= circles.isEmpty ? null : circles.first.id;
        _mosqueId ??= mosqueId;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    if (_dueDate.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    if (!isIsoLocalDate(_dueDate.text)) {
      showInvalidDateSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      if (_editing) {
        await getIt<MutationClient>().put('/api/v1/payments/${widget.paymentId}', {
          if (_amountPaid.text.trim().isNotEmpty)
            'amountPaid': num.tryParse(_amountPaid.text.trim()),
          'status': _status,
          'method': _method,
          'dueDate': _dueDate.text.trim(),
          if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
        });
      } else {
        final amount = num.tryParse(_amount.text.trim());
        final mosqueId = _mosqueId ?? currentMosqueId(context);
        if (_studentId == null ||
            _circleId == null ||
            mosqueId == null ||
            amount == null) {
          showRequiredSnack(context);
          return;
        }
        await getIt<MutationClient>().post('/api/v1/payments', {
          'studentId': _studentId,
          'circleId': _circleId,
          'mosqueId': mosqueId,
          'amount': amount,
          'dueDate': _dueDate.text.trim(),
          'status': _status,
          'method': _method,
          'cycle': _cycle,
          if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
        });
      }
      if (!mounted) return;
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
      title: _editing ? l10n.editPaymentTitle : l10n.createPaymentTitle,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (!_editing) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value: _mosqueId,
                    onChanged: (o) async {
                      final mosqueId = o?.id;
                      setState(() => _mosqueId = mosqueId);
                      if (mosqueId == null) return;
                      final students = await getIt<LookupRepository>()
                          .students(mosqueId: mosqueId);
                      final circles = await getIt<LookupRepository>()
                          .circles(mosqueId: mosqueId);
                      if (!mounted) return;
                      setState(() {
                        _students = students;
                        _circles = circles;
                        _studentId =
                            students.isEmpty ? null : students.first.id;
                        _circleId = circles.isEmpty ? null : circles.first.id;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  EntityPickerField(
                    label: l10n.fieldStudent,
                    options: _students,
                    value: _studentId,
                    onChanged: (o) => setState(() => _studentId = o?.id),
                  ),
                  const SizedBox(height: 12),
                  EntityPickerField(
                    label: l10n.fieldCircle,
                    options: _circles,
                    value: _circleId,
                    onChanged: (o) => setState(() => _circleId = o?.id),
                  ),
                  const SizedBox(height: 12),
                  LanternField(
                    controller: _amount,
                    label: l10n.fieldAmount,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                ],
                LanternField(controller: _dueDate, label: l10n.fieldDueDate),
                const SizedBox(height: 12),
                if (_editing)
                  LanternField(
                    controller: _amountPaid,
                    label: l10n.fieldAmountPaid,
                    requiredField: false,
                    keyboardType: TextInputType.number,
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(labelText: l10n.fieldStatus),
                  items: const [
                    'PENDING',
                    'PARTIAL',
                    'PAID',
                    'OVERDUE',
                    'WAIVED',
                    'REFUNDED',
                  ]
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
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration: InputDecoration(labelText: l10n.fieldPaymentMethod),
                  items: const [
                    'CASH',
                    'BANK_TRANSFER',
                    'CARD',
                    'ONLINE',
                    'OTHER',
                  ]
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(paymentMethodLabel(l10n, s)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _method = v ?? _method),
                ),
                if (!_editing) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _cycle,
                    decoration: InputDecoration(labelText: l10n.fieldPaymentCycle),
                    items: const [
                      'MONTHLY',
                      'QUARTERLY',
                      'SEMESTER',
                      'ANNUAL',
                      'ONE_TIME',
                    ]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(enumLabel(l10n, s)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _cycle = v ?? _cycle),
                  ),
                ],
                const SizedBox(height: 12),
                LanternField(
                  controller: _notes,
                  label: l10n.fieldNotesOptional,
                  requiredField: false,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                LanternSubmitButton(
                  label: l10n.saveChanges,
                  busy: _saving,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}
