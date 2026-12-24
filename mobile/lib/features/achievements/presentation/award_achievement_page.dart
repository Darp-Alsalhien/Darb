import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';

class AwardAchievementPage extends StatefulWidget {
  const AwardAchievementPage({super.key});

  @override
  State<AwardAchievementPage> createState() => _AwardAchievementPageState();
}

class _AwardAchievementPageState extends State<AwardAchievementPage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  List<LookupOption> _students = const [];
  List<LookupOption> _mosques = const [];
  String? _studentId;
  String? _mosqueId;
  String _type = 'MEMORIZATION';
  bool _loading = true;
  bool _saving = false;

  static const _types = [
    'MEMORIZATION',
    'ATTENDANCE',
    'RECITATION',
    'COMPETITION',
    'MILESTONE',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final mosques = await loadMosqueOptions();
      if (!mounted) return;
      final mosqueId =
          currentMosqueId(context) ??
          (mosques.isEmpty ? null : mosques.first.id);
      final students = await getIt<LookupRepository>().students(
        mosqueId: mosqueId,
      );
      if (!mounted) return;
      setState(() {
        _students = students;
        _mosques = mosques;
        _studentId = students.isEmpty ? null : students.first.id;
        _mosqueId = mosqueId;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    final mosqueId = _mosqueId ?? currentMosqueId(context);
    if (_studentId == null || mosqueId == null || _title.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().post('/api/v1/achievements', {
        'studentId': _studentId,
        'mosqueId': mosqueId,
        'type': _type,
        'title': _title.text.trim(),
        if (_description.text.trim().isNotEmpty)
          'description': _description.text.trim(),
      });
      if (!mounted) return;
      if (context.canPop()) context.pop();
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.awardAchievementTitle,
      bottomBar: _loading
          ? null
          : LanternSubmitButton(
              label: l10n.awardAchievementSubmit,
              busy: _saving,
              onPressed: _save,
            ),
      child: _loading
          ? const Center(child: NuqtaLoader())
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.lg,
              ),
              children: [
                DarbSectionHeader(title: l10n.sectionWho),
                MosqueScopePicker(
                  options: _mosques,
                  value: _mosqueId,
                  onChanged: (o) async {
                    final mosqueId = o?.id;
                    setState(() => _mosqueId = mosqueId);
                    if (mosqueId == null) return;
                    final students = await getIt<LookupRepository>().students(
                      mosqueId: mosqueId,
                    );
                    if (!mounted) return;
                    setState(() {
                      _students = students;
                      _studentId = students.isEmpty ? null : students.first.id;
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
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldCircleType),
                  items: [
                    for (final type in _types)
                      DropdownMenuItem(
                        value: type,
                        child: Text(achievementTypeLabel(l10n, type)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _type = v);
                  },
                ),
                const SizedBox(height: DarbSpace.sm),
                LanternField(controller: _title, label: l10n.fieldTitle),
                const SizedBox(height: DarbSpace.lg),
                DarbSectionHeader(title: l10n.sectionOptional),
                const SizedBox(height: DarbSpace.xs),
                LanternField(
                  controller: _description,
                  label: l10n.fieldDescriptionOptional,
                  requiredField: false,
                  maxLines: 3,
                ),
              ],
            ),
    );
  }
}
