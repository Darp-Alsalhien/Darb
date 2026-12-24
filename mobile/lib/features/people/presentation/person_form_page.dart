import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/audit_reason.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';
import 'user_search_block.dart';

enum PersonFormKind { student, teacher, parentStudent, mosqueAdmin }

class PersonFormPage extends StatefulWidget {
  const PersonFormPage({required this.kind, super.key});

  final PersonFormKind kind;

  @override
  State<PersonFormPage> createState() => _PersonFormPageState();
}

const _permissions = [
  'FULL_ACCESS',
  'MANAGE_STUDENTS',
  'MANAGE_TEACHERS',
  'MANAGE_CIRCLES',
  'MANAGE_PAYMENTS',
  'VIEW_REPORTS',
];

class _PersonFormPageState extends State<PersonFormPage> {
  final _query = TextEditingController();
  final _extra = TextEditingController();
  List<LookupOption> _users = const [];
  List<LookupOption> _students = const [];
  List<LookupOption> _mosques = const [];
  String? _userId;
  String? _studentId;
  String? _mosqueId;
  String _permission = 'FULL_ACCESS';
  bool _saving = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _query.dispose();
    _extra.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    try {
      _mosques = await loadMosqueOptions();
      if (!mounted) return;
      _mosqueId = currentMosqueId(context) ??
          (_mosques.isEmpty ? null : _mosques.first.id);
      if (widget.kind == PersonFormKind.parentStudent) {
        _students = await getIt<LookupRepository>().students(mosqueId: _mosqueId);
        _studentId = _students.isEmpty ? null : _students.first.id;
      }
      if (mounted) setState(() {});
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _search() async {
    if (_query.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    try {
      final users = await getIt<LookupRepository>().searchUsers(_query.text.trim());
      if (!mounted) return;
      setState(() {
        _users = users;
        _userId = users.isEmpty ? null : users.first.id;
        _searched = true;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    final mosqueId = _mosqueId ?? currentMosqueId(context);
    if (_userId == null ||
        (widget.kind != PersonFormKind.parentStudent && mosqueId == null) ||
        (widget.kind == PersonFormKind.parentStudent && _studentId == null)) {
      showRequiredSnack(context);
      return;
    }
    if (widget.kind == PersonFormKind.parentStudent ||
        widget.kind == PersonFormKind.mosqueAdmin) {
      final ok = await ensureAuditReason(context);
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    try {
      switch (widget.kind) {
        case PersonFormKind.student:
          await getIt<MutationClient>().post('/api/v1/students', {
            'userId': _userId,
            'mosqueId': mosqueId,
            if (_extra.text.trim().isNotEmpty) 'nationalId': _extra.text.trim(),
          });
        case PersonFormKind.teacher:
          await getIt<MutationClient>().post('/api/v1/teachers', {
            'userId': _userId,
            'mosqueId': mosqueId,
            if (_extra.text.trim().isNotEmpty)
              'specialization': _extra.text.trim(),
          });
        case PersonFormKind.parentStudent:
          await getIt<MutationClient>().post('/api/v1/parent-students', {
            'parentUserId': _userId,
            'studentId': _studentId,
          });
        case PersonFormKind.mosqueAdmin:
          await getIt<MutationClient>().post('/api/v1/mosque-admins', {
            'userId': _userId,
            'mosqueId': mosqueId,
            'permission': _permission,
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
    final title = switch (widget.kind) {
      PersonFormKind.student => l10n.createStudentTitle,
      PersonFormKind.teacher => l10n.createTeacherTitle,
      PersonFormKind.parentStudent => l10n.createParentLinkTitle,
      PersonFormKind.mosqueAdmin => l10n.createMosqueAdminTitle,
    };
    return LanternPage(
      title: title,
      bottomBar: LanternSubmitButton(
        label: l10n.saveChanges,
        busy: _saving,
        onPressed: _save,
      ),
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DarbSpace.pageGutter,
          DarbSpace.md,
          DarbSpace.pageGutter,
          DarbSpace.lg,
        ),
        children: [
          DarbSectionHeader(title: l10n.sectionWho),
          UserSearchBlock(
            query: _query,
            users: _users,
            selectedId: _userId,
            searched: _searched,
            onSearch: _search,
            onSelected: (user) => setState(() => _userId = user.id),
          ),
          if (widget.kind == PersonFormKind.parentStudent) ...[
            const SizedBox(height: DarbSpace.lg),
            if (needsMosquePicker(context)) ...[
              MosqueScopePicker(
                options: _mosques,
                value: _mosqueId,
                onChanged: (o) async {
                  setState(() => _mosqueId = o?.id);
                  final students = await getIt<LookupRepository>()
                      .students(mosqueId: o?.id);
                  if (!mounted) return;
                  setState(() {
                    _students = students;
                    _studentId = students.isEmpty ? null : students.first.id;
                  });
                },
              ),
              const SizedBox(height: DarbSpace.sm),
            ],
            EntityPickerField(
              label: l10n.fieldStudent,
              options: _students,
              value: _studentId,
              onChanged: (o) => setState(() => _studentId = o?.id),
            ),
          ],
          if (widget.kind == PersonFormKind.mosqueAdmin ||
              widget.kind == PersonFormKind.student ||
              widget.kind == PersonFormKind.teacher) ...[
            const SizedBox(height: DarbSpace.lg),
            MosqueScopePicker(
              options: _mosques,
              value: _mosqueId,
              onChanged: (o) => setState(() => _mosqueId = o?.id),
            ),
          ],
          if (widget.kind == PersonFormKind.student ||
              widget.kind == PersonFormKind.teacher) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbSectionHeader(title: l10n.sectionOptional),
            LanternField(
              controller: _extra,
              label: widget.kind == PersonFormKind.student
                  ? l10n.fieldNationalIdOptional
                  : l10n.fieldSpecializationOptional,
              requiredField: false,
            ),
          ],
          if (widget.kind == PersonFormKind.mosqueAdmin) ...[
            const SizedBox(height: DarbSpace.lg),
            DarbSectionHeader(title: l10n.fieldPermission),
            DropdownButtonFormField<String>(
              initialValue: _permission,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.fieldPermission),
              items: _permissions
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(
                        enumLabel(l10n, s),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _permission = v ?? _permission),
            ),
          ],
        ],
      ),
    );
  }
}
