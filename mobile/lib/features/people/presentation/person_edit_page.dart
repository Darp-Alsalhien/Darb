import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/audit_reason.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import 'person_form_page.dart';

class PersonEditPage extends StatefulWidget {
  const PersonEditPage({
    required this.kind,
    required this.id,
    super.key,
  });

  final PersonFormKind kind;
  final String id;

  @override
  State<PersonEditPage> createState() => _PersonEditPageState();
}

class _PersonEditPageState extends State<PersonEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _medicalNotes = TextEditingController();
  final _memorizedJuz = TextEditingController();
  String _permission = 'FULL_ACCESS';
  bool _available = true;
  bool _primary = false;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _medicalNotes.dispose();
    _memorizedJuz.dispose();
    super.dispose();
  }

  String get _path => switch (widget.kind) {
        PersonFormKind.student => '/api/v1/students/${widget.id}',
        PersonFormKind.teacher => '/api/v1/teachers/${widget.id}',
        PersonFormKind.parentStudent => '/api/v1/parent-students/${widget.id}',
        PersonFormKind.mosqueAdmin => '/api/v1/mosque-admins/${widget.id}',
      };

  Future<void> _load() async {
    try {
      final raw = await getIt<MutationClient>().getMap(_path);
      _first.text = switch (widget.kind) {
        PersonFormKind.student => '${raw['fullName'] ?? raw['name'] ?? ''}',
        PersonFormKind.teacher => '${raw['specialization'] ?? ''}',
        PersonFormKind.parentStudent => '${raw['relationship'] ?? ''}',
        PersonFormKind.mosqueAdmin => '${raw['permission'] ?? 'FULL_ACCESS'}',
      };
      _second.text = switch (widget.kind) {
        PersonFormKind.student => '${raw['nationalId'] ?? ''}',
        PersonFormKind.teacher => '${raw['bio'] ?? ''}',
        PersonFormKind.parentStudent => '',
        PersonFormKind.mosqueAdmin => '',
      };
      _medicalNotes.text = '${raw['medicalNotes'] ?? ''}';
      _memorizedJuz.text = raw['memorizedJuz'] == null
          ? ''
          : '${raw['memorizedJuz']}';
      _permission = '${raw['permission'] ?? 'FULL_ACCESS'}';
      _available = raw['isAvailable'] != false;
      _primary = raw['isPrimary'] == true || raw['isPrimaryAdmin'] == true;
      if (mounted) setState(() => _loading = false);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.kind == PersonFormKind.parentStudent ||
        widget.kind == PersonFormKind.mosqueAdmin) {
      final ok = await ensureAuditReason(context);
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    try {
      final body = switch (widget.kind) {
        PersonFormKind.student => {
            'fullName': _first.text.trim(),
            if (_second.text.trim().isNotEmpty) 'nationalId': _second.text.trim(),
            if (_medicalNotes.text.trim().isNotEmpty)
              'medicalNotes': _medicalNotes.text.trim(),
            if (int.tryParse(_memorizedJuz.text.trim()) != null)
              'memorizedJuz': int.parse(_memorizedJuz.text.trim()),
          },
        PersonFormKind.teacher => {
            if (_first.text.trim().isNotEmpty)
              'specialization': _first.text.trim(),
            if (_second.text.trim().isNotEmpty) 'bio': _second.text.trim(),
            'isAvailable': _available,
          },
        PersonFormKind.parentStudent => {
            if (_first.text.trim().isNotEmpty)
              'relationship': _first.text.trim(),
            'isPrimary': _primary,
          },
        PersonFormKind.mosqueAdmin => {
            'permission': _permission,
            'isPrimaryAdmin': _primary,
          },
      };
      await getIt<MutationClient>().put(_path, body);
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
    final title = switch (widget.kind) {
      PersonFormKind.student => l10n.editStudentTitle,
      PersonFormKind.teacher => l10n.editTeacherTitle,
      PersonFormKind.parentStudent => l10n.editParentLinkTitle,
      PersonFormKind.mosqueAdmin => l10n.editMosqueAdminTitle,
    };
    return LanternPage(
      title: title,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (widget.kind == PersonFormKind.mosqueAdmin)
                    DropdownButtonFormField<String>(
                      initialValue: _permission,
                      decoration:
                          InputDecoration(labelText: l10n.fieldPermission),
                      items: const [
                        'FULL_ACCESS',
                        'MANAGE_STUDENTS',
                        'MANAGE_TEACHERS',
                        'MANAGE_CIRCLES',
                        'MANAGE_PAYMENTS',
                        'VIEW_REPORTS',
                      ]
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(enumLabel(l10n, s)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _permission = v ?? _permission),
                    )
                  else
                    LanternField(
                      controller: _first,
                      label: switch (widget.kind) {
                        PersonFormKind.student => l10n.fieldFullName,
                        PersonFormKind.teacher =>
                          l10n.fieldSpecializationOptional,
                        PersonFormKind.parentStudent => l10n.fieldRelationship,
                        PersonFormKind.mosqueAdmin => l10n.fieldPermission,
                      },
                      requiredField: widget.kind == PersonFormKind.student,
                    ),
                  if (widget.kind == PersonFormKind.student ||
                      widget.kind == PersonFormKind.teacher) ...[
                    const SizedBox(height: 12),
                    LanternField(
                      controller: _second,
                      label: widget.kind == PersonFormKind.student
                          ? l10n.fieldNationalIdOptional
                          : l10n.fieldBioOptional,
                      requiredField: false,
                      maxLines: widget.kind == PersonFormKind.teacher ? 3 : 1,
                    ),
                  ],
                  if (widget.kind == PersonFormKind.student) ...[
                    const SizedBox(height: 12),
                    LanternField(
                      controller: _medicalNotes,
                      label: l10n.fieldMedicalNotesOptional,
                      requiredField: false,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    LanternField(
                      controller: _memorizedJuz,
                      label: l10n.fieldMemorizedJuzOptional,
                      requiredField: false,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  if (widget.kind == PersonFormKind.teacher)
                    SwitchListTile(
                      title: Text(l10n.fieldAvailable),
                      value: _available,
                      onChanged: (v) => setState(() => _available = v),
                    ),
                  if (widget.kind == PersonFormKind.parentStudent ||
                      widget.kind == PersonFormKind.mosqueAdmin)
                    SwitchListTile(
                      title: Text(l10n.fieldPrimary),
                      value: _primary,
                      onChanged: (v) => setState(() => _primary = v),
                    ),
                  const SizedBox(height: 20),
                  LanternSubmitButton(
                    label: l10n.saveChanges,
                    busy: _saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
    );
  }
}
