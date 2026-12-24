import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_fields.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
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

const _statusValues = [
  'PENDING',
  'PARTIAL',
  'PAID',
  'OVERDUE',
  'WAIVED',
  'REFUNDED',
];
const _methodValues = [
  'CASH',
  'BANK_TRANSFER',
  'CARD',
  'ONLINE',
  'OTHER',
];
const _cycleValues = [
  'MONTHLY',
  'QUARTERLY',
  'SEMESTER',
  'ANNUAL',
  'ONE_TIME',
];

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
    _amount.addListener(_onAmount);
    _amountPaid.addListener(_onAmount);
    _load();
  }

  void _onAmount() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amount.removeListener(_onAmount);
    _amountPaid.removeListener(_onAmount);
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
                _AmountHero(
                  controller: _editing ? _amountPaid : _amount,
                  label: _editing ? l10n.fieldAmountPaid : l10n.fieldAmount,
                  originalAmount: _editing ? _amount.text : null,
                ),
                const SizedBox(height: DarbSpace.lg),
                if (!_editing) ...[
                  DarbSectionHeader(title: l10n.sectionWho),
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
                  const SizedBox(height: DarbSpace.sm),
                  EntityPickerField(
                    label: l10n.fieldStudent,
                    options: _students,
                    value: _studentId,
                    onChanged: (o) => setState(() => _studentId = o?.id),
                  ),
                  const SizedBox(height: DarbSpace.sm),
                  EntityPickerField(
                    label: l10n.fieldCircle,
                    options: _circles,
                    value: _circleId,
                    onChanged: (o) => setState(() => _circleId = o?.id),
                  ),
                  const SizedBox(height: DarbSpace.lg),
                ],
                DarbSectionHeader(title: l10n.sectionWhen),
                DarbDateField(
                  controller: _dueDate,
                  label: l10n.fieldDueDate,
                ),
                if (!_editing) ...[
                  const SizedBox(height: DarbSpace.sm),
                  DarbChoiceField<String>(
                    label: l10n.fieldPaymentCycle,
                    values: _cycleValues,
                    selected: _cycle,
                    labelOf: (s) => enumLabel(l10n, s),
                    onChanged: (v) => setState(() => _cycle = v),
                  ),
                ],
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionHow),
                DarbChoiceField<String>(
                  label: l10n.fieldPaymentMethod,
                  values: _methodValues,
                  selected: _method,
                  labelOf: (s) => paymentMethodLabel(l10n, s),
                  onChanged: (v) => setState(() => _method = v),
                ),
                const SizedBox(height: DarbSpace.sm),
                _StatusList(
                  label: l10n.fieldStatus,
                  selected: _status,
                  onChanged: (v) => setState(() => _status = v),
                ),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                LanternField(
                  controller: _notes,
                  label: l10n.fieldNotesOptional,
                  requiredField: false,
                  maxLines: 4,
                ),
              ],
            ),
    );
  }
}

class _AmountHero extends StatelessWidget {
  const _AmountHero({
    required this.controller,
    required this.label,
    this.originalAmount,
  });

  final TextEditingController controller;
  final String label;
  final String? originalAmount;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final theme = Theme.of(context);
    final amountStyle = theme.textTheme.displayLarge?.copyWith(
      color: tokens.ink,
      fontFeatures: const [
        FontFeature.liningFigures(),
        FontFeature.tabularFigures(),
      ],
    );
    final hintStyle = theme.textTheme.displayLarge?.copyWith(
      color: tokens.muted,
      fontFeatures: const [
        FontFeature.liningFigures(),
        FontFeature.tabularFigures(),
      ],
    );
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: tokens.muted),
            ),
          ),
          const SizedBox(height: DarbSpace.xs),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Semantics(
                label: label,
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: amountStyle,
                  decoration: InputDecoration(
                    filled: false,
                    hintText: '0',
                    hintStyle: hintStyle,
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: tokens.outline, width: 1),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: tokens.outline, width: 1),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: tokens.lantern, width: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (originalAmount != null && originalAmount!.trim().isNotEmpty) ...[
            const SizedBox(height: DarbSpace.xs),
            Text(
              '${AppLocalizations.of(context).fieldAmount}  $originalAmount',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  const _StatusList({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return DarbGroup(
      title: label,
      children: [
        for (final status in _statusValues)
          DarbTile(
            leading: DarbIconBadge(
              icon: Icons.payments_outlined,
              tone: toneForStatus(status),
            ),
            title: statusLabel(l10n, status),
            trailing: status == selected
                ? Nuqta(size: 8, color: tokens.gold)
                : null,
            onTap: () => onChanged(status),
          ),
      ],
    );
  }
}
