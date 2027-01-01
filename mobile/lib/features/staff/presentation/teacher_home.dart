import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/quran/surahs.dart';
import '../../../core/network/mutation_client.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../family/domain/attention.dart';
import '../../family/presentation/family_cubit.dart';
import '../../family/presentation/family_widgets.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../data/staff_repository.dart';
import 'staff_widgets.dart';
import 'teacher_cubit.dart';

const kRecitationGrades = [
  'EXCELLENT',
  'VERY_GOOD',
  'GOOD',
  'ACCEPTABLE',
  'POOR',
];

/// Waiting recitations shown at once.
const _shown = 5;

/// The teacher's home: today's circles first, then what waits for them.
class TeacherHome extends StatelessWidget {
  const TeacherHome({
    required this.header,
    required this.footer,
    this.teacherId,
    super.key,
  });

  final List<Widget> header;
  final List<Widget> footer;
  final String? teacherId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(teacherId),
      create: (_) => TeacherCubit(
        StaffRepository(getIt<MutationClient>()),
        teacherId: teacherId,
      )..load(),
      child: BlocBuilder<TeacherCubit, TeacherState>(
        builder: (context, state) {
          final cubit = context.read<TeacherCubit>();
          final sections = [
            ...header,
            ..._sections(context, state, cubit),
            ...footer,
          ];
          return RefreshIndicator(
            color: AppThemeTokens.of(context).lantern,
            onRefresh: cubit.load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.md,
                DarbSpace.pageGutter,
                DarbSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, section) in sections.indexed) ...[
                    if (i > 0) const SizedBox(height: DarbSpace.md),
                    section,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _sections(
    BuildContext context,
    TeacherState state,
    TeacherCubit cubit,
  ) {
    final l10n = AppLocalizations.of(context);
    final circles = state.circles.data;
    final enrollments = state.enrollments.data?.where((e) => e.active);
    final now = staffClock();
    final today = isoDay(now);

    Future<void> take(StaffCircle circle) async {
      await context.push('/attendance/roster?circleId=${circle.id}');
      if (!cubit.isClosed) await cubit.load();
    }

    Widget row(StaffCircle circle, {required bool primary}) {
      final records = state.attendance[circle.id];
      return TodayCircleRow(
        circle: circle,
        primary: primary,
        students: enrollments?.where((e) => e.circleId == circle.id).length,
        recorded: Loadable(
          data: recordedOn(today, circle.id, enrollments, records?.data),
          failed: records?.failed ?? false,
        ),
        onTake: () => take(circle),
        onRetry: () => cubit.loadAttendance(circle.id),
      );
    }

    return [
      LoadablePanel<List<StaffCircle>>(
        title: l10n.staffToday,
        value: state.circles,
        onRetry: cubit.loadCircles,
        isEmpty: (rows) => rows.isEmpty,
        empty: l10n.staffNoCircles,
        builder: (rows) {
          final due = [
            for (final c in rows)
              if (c.meetsOn(now) ?? true) c,
          ];
          final others = [
            for (final c in rows)
              if (!due.contains(c)) c,
          ];
          return [
            if (due.isEmpty) ...[
              Text(l10n.staffNoneToday),
              const SizedBox(height: DarbSpace.sm),
            ],
            if (state.enrollments.failed)
              RetryNote(onRetry: cubit.loadEnrollments),
            for (final circle in due) row(circle, primary: true),
            if (others.isNotEmpty) ...[
              Text(
                l10n.staffOtherCircles,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: DarbSpace.xs),
              for (final circle in others) row(circle, primary: false),
            ],
          ];
        },
      ),
      if (circles != null && circles.isNotEmpty) ...[
        _GradingPanel(state: state, circles: circles),
        for (final circle in circles)
          CircleWeekPanel(
            circle: circle,
            week: state.weeks[circle.id] ?? const Loadable(),
            onRetry: () => cubit.loadWeek(circle.id),
          ),
        _careHints(context, state, cubit, circles),
      ],
    ];
  }

  /// Students with several absences in the last two weeks.
  Widget _careHints(
    BuildContext context,
    TeacherState state,
    TeacherCubit cubit,
    List<StaffCircle> circles,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final now = staffClock();
    final since = isoDay(DateTime(now.year, now.month, now.day - 13));
    final loaded = [for (final c in circles) state.attendance[c.id]];
    final failed =
        state.enrollments.failed || loaded.any((a) => a?.failed ?? false);
    final ready =
        state.enrollments.data != null && loaded.every((a) => a?.data != null);
    final absences = <String, int>{};
    for (final records in loaded) {
      for (final r in records?.data ?? const <RosterRecord>[]) {
        if (r.status == 'ABSENT' && r.date.compareTo(since) >= 0) {
          absences.update(r.enrollmentId, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    final hints = [
      for (final e in state.enrollments.data ?? const <StaffEnrollment>[])
        if (e.active && (absences[e.id] ?? 0) >= 2) e,
    ];
    return JourneyPanel(
      title: l10n.staffCareTitle,
      subtitle: l10n.staffCareSubtitle,
      children: [
        if (failed)
          RetryNote(
            onRetry: () {
              cubit.loadEnrollments();
              for (final c in circles) {
                cubit.loadAttendance(c.id);
              }
            },
          )
        else if (!ready)
          const Center(child: CircularProgressIndicator.adaptive())
        else if (hints.isEmpty)
          Text(l10n.staffCareNone, style: TextStyle(color: tokens.muted))
        else
          for (final e in hints)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.favorite_outline, color: tokens.lantern),
              title: Text(isolateName(context, e.studentName)),
              subtitle: Text(
                '${isolateName(context, e.circleName)} · '
                '${l10n.staffAbsences(absences[e.id]!)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/students/${e.studentId}'),
            ),
      ],
    );
  }
}

/// Recitations students logged themselves, graded with one tap.
class _GradingPanel extends StatelessWidget {
  const _GradingPanel({required this.state, required this.circles});

  final TeacherState state;
  final List<StaffCircle> circles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TeacherCubit>();
    final loaded = [for (final c in circles) state.recitations[c.id]];
    final failed = loaded.any((r) => r?.failed ?? false);
    final ready = loaded.every((r) => r?.data != null);
    // What was graded here stays in view, so that it can be corrected.
    final items = [
      for (final rows in loaded)
        for (final item in rows?.data ?? const <StaffRecitation>[])
          if (item.waiting || state.grades.containsKey(item.id)) item,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final names = {for (final c in circles) c.id: c.name};
    var open = 0;
    final visible = [
      for (final item in items)
        if (state.grades.containsKey(item.id) || open++ < _shown) item,
    ];
    return JourneyPanel(
      title: l10n.staffWaitingTitle,
      subtitle: l10n.staffWaitingSubtitle,
      children: [
        if (failed)
          RetryNote(
            onRetry: () {
              for (final c in circles) {
                cubit.loadRecitations(c.id);
              }
            },
          ),
        if (!failed && !ready)
          const Center(child: CircularProgressIndicator.adaptive())
        else if (ready && items.isEmpty)
          Text(
            l10n.staffWaitingNone,
            style: TextStyle(color: AppThemeTokens.of(context).muted),
          ),
        for (final item in visible)
          _Waiting(
            key: ValueKey('waiting-${item.id}'),
            item: item,
            circleName: names[item.circleId] ?? '',
            mark: state.grades[item.id],
          ),
        if (visible.length < items.length)
          Text(l10n.staffWaitingMore(items.length - visible.length)),
      ],
    );
  }
}

class _Waiting extends StatefulWidget {
  const _Waiting({
    required this.item,
    required this.circleName,
    this.mark,
    super.key,
  });

  final StaffRecitation item;
  final String circleName;
  final GradeMark? mark;

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting> {
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final item = widget.item;
    final mark = widget.mark;
    final grade = mark?.grade;
    final name = isolateName(context, item.studentName);
    final choose = grade == null || _changing;
    return Padding(
      padding: const EdgeInsets.only(bottom: DarbSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: text.titleSmall),
          Text(
            [
              l10n.familySurahAyat(
                surahName(item.surah, l10n.localeName),
                item.ayahFrom,
                item.ayahTo,
              ),
              shortDate(context, item.date),
              isolateName(context, widget.circleName),
            ].join(' · '),
            style: text.bodySmall?.copyWith(color: tokens.muted),
          ),
          if (mark?.failed ?? false)
            Text(
              l10n.staffGradeFailed,
              style: text.bodyMedium?.copyWith(color: tokens.danger),
            ),
          if (choose) ...[
            const SizedBox(height: DarbSpace.xs),
            Semantics(
              container: true,
              label: l10n.staffGradeFor(name),
              child: Wrap(
                spacing: DarbSpace.xs,
                runSpacing: DarbSpace.xs,
                children: [
                  for (final value in kRecitationGrades)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: DarbSpace.sm,
                        ),
                        backgroundColor: value == grade ? tokens.sunken : null,
                      ),
                      onPressed: () {
                        setState(() => _changing = false);
                        context.read<TeacherCubit>().grade(item, value);
                      },
                      child: Text(enumLabel(l10n, value)),
                    ),
                ],
              ),
            ),
          ] else
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: DarbSpace.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      mark!.saving ? Icons.schedule : Icons.check_circle,
                      size: 20,
                      color: mark.saving ? tokens.muted : tokens.success,
                    ),
                    const SizedBox(width: DarbSpace.xxs),
                    Flexible(
                      child: Text(
                        mark.saving
                            ? l10n.staffGradeSaving(enumLabel(l10n, grade))
                            : l10n.staffGraded(enumLabel(l10n, grade)),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: mark.saving
                      ? null
                      : () => setState(() => _changing = true),
                  child: Text(l10n.staffGradeChange),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
