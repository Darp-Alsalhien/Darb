import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/form_guards.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/session/auth_session_cubit.dart';
import '../../auth/presentation/session/auth_session_state.dart';
import '../../lookups/domain/entities/lookup_option.dart';

class GenerateReportPage extends StatefulWidget {
  const GenerateReportPage({super.key});

  @override
  State<GenerateReportPage> createState() => _GenerateReportPageState();
}

class _GenerateReportPageState extends State<GenerateReportPage> {
  final _title = TextEditingController();
  final _filters = TextEditingController();
  String _type = 'ATTENDANCE_SUMMARY';
  List<LookupOption> _mosques = const [];
  String? _mosqueId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final mosques = await loadMosqueOptions();
      if (!mounted) return;
      setState(() {
        _mosques = mosques;
        _mosqueId = currentMosqueId(context) ??
            (mosques.isEmpty ? null : mosques.first.id);
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _filters.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final mosqueId = _mosqueId ?? currentMosqueId(context);
    if (mosqueId == null || _title.text.trim().isEmpty) {
      showRequiredSnack(context);
      return;
    }
    final userId = context.read<AuthSessionCubit>().state.mapOrNull(
          authenticated: (s) => s.session.userId,
        );
    setState(() => _saving = true);
    try {
      await getIt<MutationClient>().post('/api/v1/reports', {
        'mosqueId': mosqueId,
        'generatedBy': userId,
        'type': _type,
        'title': _title.text.trim(),
        if (_filters.text.trim().isNotEmpty) 'filters': _filters.text.trim(),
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
      title: l10n.generateReportTitle,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          MosqueScopePicker(
            options: _mosques,
            value: _mosqueId,
            onChanged: (o) => setState(() => _mosqueId = o?.id),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _type,
            items: const [
              'ATTENDANCE_SUMMARY',
              'FINANCIAL',
              'STUDENT_PROGRESS',
              'TEACHER_PERFORMANCE',
              'ENROLLMENT',
            ]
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
          LanternField(controller: _title, label: l10n.fieldTitle),
          const SizedBox(height: 12),
          LanternField(
            controller: _filters,
            label: l10n.fieldFilters,
            requiredField: false,
          ),
          const SizedBox(height: 20),
          LanternSubmitButton(
            label: l10n.generateReportSubmit,
            busy: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
