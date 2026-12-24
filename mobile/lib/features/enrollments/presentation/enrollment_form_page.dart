import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/entity_picker_field.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';
import '../../lookups/domain/repositories/lookup_repository.dart';

class EnrollmentFormPage extends StatefulWidget {
  const EnrollmentFormPage({super.key});

  @override
  State<EnrollmentFormPage> createState() => _EnrollmentFormPageState();
}

class _EnrollmentFormPageState extends State<EnrollmentFormPage> {
  List<LookupOption> _students = const [];
  List<LookupOption> _circles = const [];
  List<LookupOption> _mosques = const [];
  String? _studentId;
  String? _circleId;
  String? _mosqueId;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? mosqueId}) async {
    try {
      final mosques = await loadMosqueOptions();
      if (!mounted) return;
      final scopedMosque = mosqueId ??
          currentMosqueId(context) ??
          (mosques.isEmpty ? null : mosques.first.id);
      final students =
          await getIt<LookupRepository>().students(mosqueId: scopedMosque);
      final circles =
          await getIt<LookupRepository>().circles(mosqueId: scopedMosque);
      if (!mounted) return;
      setState(() {
        _mosques = mosques;
        _mosqueId = scopedMosque;
        _students = students;
        _circles = circles;
        _studentId = students.isEmpty ? null : students.first.id;
        _circleId = circles.isEmpty ? null : circles.first.id;
        _loading = false;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _save() async {
    if (_studentId == null || _circleId == null) {
      showRequiredSnack(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().post('/api/v1/enrollments', {
        'studentId': _studentId,
        'circleId': _circleId,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LanternPage(
      title: l10n.createEnrollmentTitle,
      child: _loading
          ? const Center(child: NuqtaLoader())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (needsMosquePicker(context)) ...[
                  MosqueScopePicker(
                    options: _mosques,
                    value: _mosqueId,
                    onChanged: (o) {
                      setState(() => _mosqueId = o?.id);
                      _load(mosqueId: o?.id);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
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
                const SizedBox(height: 20),
                LanternSubmitButton(
                  label: l10n.createEnrollmentSubmit,
                  busy: _saving,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}
