import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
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

const _reportTypes = [
  'ATTENDANCE_SUMMARY',
  'FINANCIAL',
  'STUDENT_PROGRESS',
  'TEACHER_PERFORMANCE',
  'ENROLLMENT',
];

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

  IconData _iconFor(String type) {
    return switch (type) {
      'ATTENDANCE_SUMMARY' => Icons.event_available_outlined,
      'FINANCIAL' => Icons.payments_outlined,
      'STUDENT_PROGRESS' => Icons.menu_book_outlined,
      'TEACHER_PERFORMANCE' => Icons.school_outlined,
      'ENROLLMENT' => Icons.group_add_outlined,
      _ => Icons.description_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return LanternPage(
      title: l10n.generateReportTitle,
      bottomBar: LanternSubmitButton(
        label: l10n.generateReportSubmit,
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
          DarbSectionHeader(title: l10n.fieldMosque),
          MosqueScopePicker(
            options: _mosques,
            value: _mosqueId,
            onChanged: (o) => setState(() => _mosqueId = o?.id),
          ),
          const SizedBox(height: DarbSpace.lg),
          DarbGroup(
            title: l10n.sectionReportKind,
            children: [
              for (final type in _reportTypes)
                DarbTile(
                  leading: DarbIconBadge(icon: _iconFor(type)),
                  title: enumLabel(l10n, type),
                  trailing: type == _type
                      ? Nuqta(size: 8, color: tokens.gold)
                      : null,
                  onTap: () => setState(() => _type = type),
                ),
            ],
          ),
          const SizedBox(height: DarbSpace.lg),
          DarbSectionHeader(title: l10n.sectionDetails),
          LanternField(controller: _title, label: l10n.fieldTitle),
          const SizedBox(height: DarbSpace.lg),
          DarbSectionHeader(title: l10n.sectionOptional),
          LanternField(
            controller: _filters,
            label: l10n.fieldFilters,
            requiredField: false,
            hint: l10n.fieldFiltersHint,
            maxLines: 4,
          ),
        ],
      ),
    );
  }
}
