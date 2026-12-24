import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di.dart';
import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/ui/darb_mark.dart';
import '../../../../core/ui/entity_picker_field.dart';
import '../../../../core/ui/lookup_scope.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../lookups/domain/entities/lookup_option.dart';
import '../../../lookups/domain/repositories/lookup_repository.dart';
import '../../../workspace/presentation/mosque_context_cubit.dart';
import '../../../workspace/presentation/workspace_cubit.dart';
import '../../../workspace/presentation/workspace_state.dart';
import '../../domain/entities/circle_create_input.dart';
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
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: tokens.sky,
      appBar: AppBar(
        title: Text(l10n.createCircleTitle),
        backgroundColor: tokens.sky,
        foregroundColor: tokens.ink,
      ),
      body: BlocConsumer<CreateCircleCubit, CreateCircleState>(
        listenWhen: (prev, next) =>
            (!prev.success && next.success) ||
            (prev.errorMessage != next.errorMessage &&
                next.errorMessage != null),
        listener: (context, state) {
          if (state.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.createCircleSuccess)),
            );
            if (context.canPop()) context.pop();
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.errorMessage != null) ...[
                    _ErrorBanner(
                      message: state.errorMessage!,
                      tokens: tokens,
                    ),
                    const SizedBox(height: 16),
                  ],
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
                  const SizedBox(height: 12),
                  EntityPickerField(
                    label: l10n.fieldTeacher,
                    options: _teachers,
                    value: _teacherId,
                    onChanged: (o) => setState(() => _teacherId = o?.id),
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _name,
                    label: l10n.fieldCircleName,
                    tokens: tokens,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CircleLevel>(
                    initialValue: _level,
                    decoration: InputDecoration(
                      labelText: l10n.fieldCircleLevel,
                      filled: true,
                      fillColor: tokens.fieldFill,
                    ),
                    dropdownColor: tokens.surface,
                    items: CircleLevel.values
                        .map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(enumLabel(l10n, l.apiValue)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: state.submitting
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() => _level = value);
                          },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CircleType>(
                    initialValue: _type,
                    decoration: InputDecoration(
                      labelText: l10n.fieldCircleType,
                      filled: true,
                      fillColor: tokens.fieldFill,
                    ),
                    dropdownColor: tokens.surface,
                    items: CircleType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(enumLabel(l10n, t.apiValue)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: state.submitting
                        ? null
                        : (value) {
                            if (value == null) return;
                            setState(() => _type = value);
                          },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CircleStatus?>(
                    initialValue: _status,
                    decoration: InputDecoration(
                      labelText: l10n.fieldCircleStatusOptional,
                      filled: true,
                      fillColor: tokens.fieldFill,
                    ),
                    dropdownColor: tokens.surface,
                    items: [
                      DropdownMenuItem<CircleStatus?>(
                        value: null,
                        child: Text(l10n.fieldNone),
                      ),
                      ...CircleStatus.values.map(
                        (s) => DropdownMenuItem<CircleStatus?>(
                          value: s,
                          child: Text(enumLabel(l10n, s.apiValue)),
                        ),
                      ),
                    ],
                    onChanged: state.submitting
                        ? null
                        : (value) => setState(() => _status = value),
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _capacity,
                    label: l10n.fieldCapacityOptional,
                    tokens: tokens,
                    keyboardType: TextInputType.number,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _startTime,
                    label: l10n.fieldStartTimeOptional,
                    tokens: tokens,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _endTime,
                    label: l10n.fieldEndTimeOptional,
                    tokens: tokens,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _daysOfWeek,
                    label: l10n.fieldDaysOfWeekOptional,
                    tokens: tokens,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _roomOrLink,
                    label: l10n.fieldRoomOrLinkOptional,
                    tokens: tokens,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _lateThreshold,
                    label: l10n.fieldLateThresholdOptional,
                    tokens: tokens,
                    keyboardType: TextInputType.number,
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _monthlyFee,
                    label: l10n.fieldMonthlyFeeOptional,
                    tokens: tokens,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    required: false,
                    requiredMessage: l10n.fieldRequired,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: tokens.lantern,
                      foregroundColor: tokens.ink,
                    ),
                    onPressed: state.submitting || _teachersLoading
                        ? null
                        : () => _submit(context),
                    child: state.submitting
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: NuqtaLoader(
                              size: 8,
                              color: tokens.onLantern,
                            ),
                          )
                        : Text(
                            l10n.createCircleSubmit,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: tokens.ink,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required AppThemeTokens tokens,
    required String requiredMessage,
    TextInputType? keyboardType,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: tokens.ink),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: tokens.fieldFill,
      ),
      validator: (value) {
        if (!required) return null;
        if (value == null || value.trim().isEmpty) {
          return requiredMessage;
        }
        return null;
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
        if (_teacherId == null ||
            filtered.every((t) => t.id != _teacherId)) {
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
    final capacity =
        capacityText.isEmpty ? null : int.tryParse(capacityText);
    final lateText = _lateThreshold.text.trim();
    final late =
        lateText.isEmpty ? null : int.tryParse(lateText);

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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.tokens,
  });

  final String message;
  final AppThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: tokens.lantern),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: tokens.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
