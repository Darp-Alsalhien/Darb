import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_card.dart';
import '../../../../core/ui/darb_fields.dart';
import '../../../../core/ui/darb_list.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../core/ui/darb_status.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/lantern_form.dart';
import '../../../../core/ui/lookup_scope.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../../workspace/presentation/mosque_context_cubit.dart';
import '../../../workspace/presentation/workspace_cubit.dart';
import '../../../workspace/presentation/workspace_state.dart';
import '../../domain/entities/circle_create_input.dart';
import '../circle_days_field.dart';
import 'create_circle_cubit.dart';
import 'create_circle_state.dart';

/// Create circle form (Lantern Night via [AppThemeTokens]).
class CreateCirclePage extends StatelessWidget {
  const CreateCirclePage({
    required this.cubit,
    super.key,
  });

  final CreateCircleCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: const _CreateCircleView(),
    );
  }
}

class _CreateCircleView extends StatefulWidget {
  const _CreateCircleView();

  @override
  State<_CreateCircleView> createState() => _CreateCircleViewState();
}

class _CreateCircleViewState extends State<_CreateCircleView> {
  final _formKey = GlobalKey<FormState>();
  String? _mosqueId;
  String? _teacherId;
  List<LookupOption> _mosques = const [];
  List<LookupOption> _teachers = const [];
  final _name = TextEditingController();
  final _capacity = TextEditingController();
  final _startTime = TextEditingController();
  final _endTime = TextEditingController();
  final _daysOfWeek = TextEditingController();
  final _roomOrLink = TextEditingController();
  final _lateThreshold = TextEditingController();
  final _monthlyFee = TextEditingController();

  CircleLevel _level = CircleLevel.beginner;
  CircleType _type = CircleType.inPerson;
  CircleStatus? _status;
  bool _teachersLoading = false;
  int _teacherLoadGen = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLookups());
  }

  Future<void> _loadLookups() async {
    if (!mounted) return;
    try {
      final mosques = await getIt<LookupRepository>().mosques();
      if (!mounted) return;
      final profile = context.read<WorkspaceCubit>().state.mapOrNull(
            ready: (s) => s.profile,
          );
      final selectedMosque = context.read<MosqueContextCubit>().state;
      final mosqueId = selectedMosque ??
          profile?.mosqueId ??
          (mosques.isEmpty ? null : mosques.first.id);
      final teachers =
          await getIt<LookupRepository>().teachers(mosqueId: mosqueId);
      if (!mounted) return;
      final filtered = teachersForMosque(teachers, mosqueId);
      setState(() {
        _mosques = mosques;
        _teachers = filtered;
        _mosqueId = mosqueId;
        _teacherId = profile?.teacherId ??
            (filtered.isEmpty ? null : filtered.first.id);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);

    return BlocConsumer<CreateCircleCubit, CreateCircleState>(
      listenWhen: (prev, next) =>
          (!prev.success && next.success) ||
          (prev.errorMessage != next.errorMessage && next.errorMessage != null),
      listener: (context, state) {
        if (state.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.createCircleSuccess)),
          );
          if (context.canPop()) context.pop();
        }
      },
      builder: (context, state) {
        return LanternPage(
          title: l10n.createCircleTitle,
          bottomBar: LanternSubmitButton(
            label: l10n.createCircleSubmit,
            busy: state.submitting,
            onPressed: state.submitting || _teachersLoading
                ? null
                : () => _submit(context),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.lg,
              ),
              children: [
                if (state.errorMessage != null) ...[
                  DarbCard(
                    tone: DarbCardTone.sunken,
                    child: Text(
                      state.errorMessage!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: tokens.danger),
                    ),
                  ),
                  const SizedBox(height: DarbSpace.lg),
                ],
                _Section(
                  title: l10n.sectionIdentity,
                  children: [
                    EntityPickerField(
                      label: l10n.fieldMosque,
                      options: _mosques,
                      value: _mosqueId,
                      onChanged: (o) {
                        final mosqueId = o?.id;
                        setState(() {
                          _mosqueId = mosqueId;
                          _teacherId = null;
                          _teachers = const [];
                        });
                        unawaited(_reloadTeachers(mosqueId));
                      },
                    ),
                    EntityPickerField(
                      label: l10n.fieldTeacher,
                      options: _teachers,
                      value: _teacherId,
                      onChanged: (o) => setState(() => _teacherId = o?.id),
                    ),
                    LanternField(
                      controller: _name,
                      label: l10n.fieldCircleName,
                    ),
                    DarbChoiceField<CircleLevel>(
                      label: l10n.fieldCircleLevel,
                      values: CircleLevel.values,
                      selected: _level,
                      enabled: !state.submitting,
                      labelOf: (level) => enumLabel(l10n, level.apiValue),
                      onChanged: (value) => setState(() => _level = value),
                    ),
                    DarbChoiceField<CircleType>(
                      label: l10n.fieldCircleType,
                      values: CircleType.values,
                      selected: _type,
                      enabled: !state.submitting,
                      labelOf: (type) => enumLabel(l10n, type.apiValue),
                      onChanged: (value) => setState(() => _type = value),
                    ),
                  ],
                ),
                const SizedBox(height: DarbSpace.lg),
                _Section(
                  title: l10n.sectionSchedule,
                  children: [
                    CircleDaysField(controller: _daysOfWeek),
                    _TimePair(
                      start: _startTime,
                      end: _endTime,
                      startLabel: l10n.fieldStartTimeOptional,
                      endLabel: l10n.fieldEndTimeOptional,
                    ),
                  ],
                ),
                const SizedBox(height: DarbSpace.lg),
                _Section(
                  title: l10n.sectionPlace,
                  children: [
                    LanternField(
                      controller: _roomOrLink,
                      label: l10n.fieldRoomOrLinkOptional,
                      requiredField: false,
                    ),
                    LanternField(
                      controller: _capacity,
                      label: l10n.fieldCapacityOptional,
                      requiredField: false,
                      keyboardType: TextInputType.number,
                    ),
                    LanternField(
                      controller: _lateThreshold,
                      label: l10n.fieldLateThresholdOptional,
                      requiredField: false,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
                const SizedBox(height: DarbSpace.lg),
                _Section(
                  title: l10n.sectionOptional,
                  children: [
                    DarbChoiceField<CircleStatus?>(
                      label: l10n.fieldCircleStatusOptional,
                      values: [null, ...CircleStatus.values],
                      selected: _status,
                      requiredField: false,
                      enabled: !state.submitting,
                      labelOf: (status) => status == null
                          ? l10n.fieldNone
                          : statusLabel(l10n, status.apiValue),
                      toneOf: (status) => status == null
                          ? null
                          : toneForStatus(status.apiValue),
                      onChanged: (value) => setState(() => _status = value),
                    ),
                    LanternField(
                      controller: _monthlyFee,
                      label: l10n.fieldMonthlyFeeOptional,
                      requiredField: false,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _reloadTeachers(String? mosqueId) async {
    final gen = ++_teacherLoadGen;
    setState(() => _teachersLoading = true);
    try {
      final teachers =
          await getIt<LookupRepository>().teachers(mosqueId: mosqueId);
      if (!mounted || gen != _teacherLoadGen) return;
      final filtered = teachersForMosque(teachers, mosqueId);
      setState(() {
        _teachers = filtered;
        if (_teacherId == null || filtered.every((t) => t.id != _teacherId)) {
          _teacherId = filtered.isEmpty ? null : filtered.first.id;
        }
      });
    } catch (e) {
      if (!mounted || gen != _teacherLoadGen) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted && gen == _teacherLoadGen) {
        setState(() => _teachersLoading = false);
      }
    }
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final capacityText = _capacity.text.trim();
    final capacity = capacityText.isEmpty ? null : int.tryParse(capacityText);
    final lateText = _lateThreshold.text.trim();
    final late = lateText.isEmpty ? null : int.tryParse(lateText);

    if (_mosqueId == null || _teacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).fieldRequired)),
      );
      return;
    }
    context.read<CreateCircleCubit>().submit(
          mosqueId: _mosqueId!,
          teacherId: _teacherId!,
          name: _name.text,
          level: _level,
          type: _type,
          status: _status,
          capacity: capacity,
          startTime: _startTime.text,
          endTime: _endTime.text,
          daysOfWeek: _daysOfWeek.text,
          roomOrLink: _roomOrLink.text,
          lateThresholdMinutes: late,
          monthlyFee: _monthlyFee.text,
        );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarbSectionHeader(title: title),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: DarbSpace.sm),
          children[i],
        ],
      ],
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
