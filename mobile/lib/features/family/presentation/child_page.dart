import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/quran/surahs.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/presentation/attendance_labels.dart';
import '../../journey/domain/entities/journey.dart';
import '../../journey/domain/repositories/journey_repository.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../../journey/presentation/widgets/week_chart.dart';
import '../../treasury/presentation/treasure_thumb.dart';
import '../../treasury/presentation/treasure_viewer.dart';
import '../../treasury/presentation/treasury_grid.dart';
import '../data/family_repository.dart';
import '../domain/attention.dart';
import '../domain/family_models.dart';
import 'encourage_sheet.dart';
import 'excuse_sheet.dart';
import 'family_cubit.dart';
import 'family_widgets.dart';
import 'parent_home.dart';

/// `/family/{childId}`: everything a parent may see about one child.
class ChildPage extends StatelessWidget {
  const ChildPage({required this.childId, super.key});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => FamilyCubit(
        getIt<FamilyRepository>(),
        getIt<JourneyRepository>(),
        childId: childId,
      )..load(),
      child: BlocBuilder<FamilyCubit, FamilyState>(
        builder: (context, state) {
          final cubit = context.read<FamilyCubit>();
          final child = state.child(childId);
          final Widget body;
          if (state.children.data == null) {
            body = state.children.failed
                ? DarbMessagePane(
                    icon: Icons.cloud_off_outlined,
                    title: l10n.familyChildrenFailed,
                    actionLabel: l10n.retry,
                    onAction: cubit.load,
                  )
                : const Padding(
                    padding: EdgeInsets.all(DarbSpace.pageGutter),
                    child: DarbSkeletonList(rows: 4),
                  );
          } else if (child == null) {
            body = DarbMessagePane(
              icon: Icons.lock_outline,
              title: l10n.familyUnavailableTitle,
              body: l10n.familyUnavailableBody,
              actionLabel: l10n.familyBackHome,
              onAction: () => context.go('/home'),
            );
          } else {
            body = _Detail(child: child, state: state);
          }
          return LanternPage(title: child?.name ?? l10n.navHome, child: body);
        },
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.child, required this.state});

  final Child child;
  final FamilyState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final cubit = context.read<FamilyCubit>();
    final id = child.id;
    final data = state.of(id);
    final name = isolateName(context, child.name);
    final siblings = state.children.data!;
    final journey = data.journey.data;
    void retry(ChildPart part) => cubit.fetch(id, part);

    final sections = <Widget>[
      if (siblings.length > 1)
        Wrap(
          spacing: DarbSpace.xs,
          runSpacing: DarbSpace.xs,
          children: [
            for (final sibling in siblings)
              ChoiceChip(
                label: Text(isolateName(context, sibling.name)),
                selected: sibling.id == id,
                onSelected: (_) {
                  if (sibling.id != id) {
                    context.pushReplacement('/family/${sibling.id}');
                  }
                },
              ),
          ],
        ),
      FilledButton.icon(
        onPressed: () async {
          final sent = await showEncourageSheet(
            context,
            childId: id,
            childName: child.name,
          );
          if (sent && !cubit.isClosed) retry(ChildPart.encouragements);
        },
        icon: const Icon(Icons.favorite_outline),
        label: Text(l10n.familyEncourage(name), textAlign: TextAlign.center),
      ),
      if (data.journey.failed)
        JourneyPanel(
          title: l10n.familyWeekTitle,
          children: [
            RetryNote(
              message: l10n.familyWeekFailed(name),
              onRetry: () => retry(ChildPart.journey),
            ),
          ],
        )
      else if (journey == null)
        const DarbSkeletonList(rows: 2),
      if (journey != null) ...[
        PathCard(journey: journey, aspectRatio: 1),
        JourneyStats(journey: journey),
        FigureRow(figures: [attendanceFigure(l10n, journey.week)]),
        JourneyPanel(
          title: l10n.journeyChartTitle,
          children: [WeekChart(history: journey.history)],
        ),
        if (journey.circles.isEmpty)
          JourneyPanel(
            title: l10n.familyRankTitle,
            children: [Text(l10n.familyNoCircle(name))],
          ),
        for (final circle in journey.circles)
          _ranking(context, data, circle, name),
      ],
      _badges(context, data, name),
      LoadablePanel(
        title: l10n.goalsTitle,
        value: data.goals,
        onRetry: () => retry(ChildPart.goals),
        isEmpty: (goals) => goals.isEmpty,
        empty: l10n.familyNoGoals,
        builder: (goals) {
          // Open goals first, by due date; finished ones after.
          final sorted = [...goals]
            ..sort((a, b) {
              if (a.completed != b.completed) return a.completed ? 1 : -1;
              return (a.dueDate ?? '').compareTo(b.dueDate ?? '');
            });
          return [for (final goal in sorted) _GoalRow(goal: goal)];
        },
      ),
      LoadablePanel(
        title: l10n.familyRecitationsTitle,
        value: data.recitations,
        onRetry: () => retry(ChildPart.recitations),
        isEmpty: (rows) => rows.isEmpty,
        empty: l10n.familyNoRecitations,
        builder: (rows) => [
          for (final entry in rows)
            _RecitationRow(entry: entry, childName: name),
        ],
      ),
      LoadablePanel(
        title: l10n.familyAttendanceTitle,
        value: data.attendance,
        onRetry: () => retry(ChildPart.attendance),
        isEmpty: (rows) => _lastWeeks(rows).isEmpty,
        empty: l10n.familyNoAttendance,
        builder: (rows) => [
          for (final record in _lastWeeks(rows))
            _AttendanceRow(
              record: record,
              onExcuse: () async {
                final sent = await showExcuseSheet(
                  context,
                  childName: child.name,
                  record: record,
                );
                if (sent && !cubit.isClosed) await cubit.load();
              },
            ),
        ],
      ),
      LoadablePanel(
        title: l10n.familySentListTitle,
        value: data.encouragements,
        onRetry: () => retry(ChildPart.encouragements),
        isEmpty: (items) => items.isEmpty,
        empty: l10n.familyNoEncouragements,
        builder: (items) => [
          for (final item in items.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: DarbSpace.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    encouragementText(l10n, item.code),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    [
                      l10n.journeyEncouragementFrom(
                        isolateName(context, item.parentName),
                      ),
                      if (item.createdAt case final at?)
                        shortDate(context, at.toIso8601String()),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: tokens.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    ];

    return RefreshIndicator(
      color: tokens.lantern,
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
  }

  Widget _ranking(
    BuildContext context,
    ChildData data,
    CircleRef circle,
    String name,
  ) {
    final board = data.boards[circle.id];
    final value = board?.data;
    if (value != null) {
      return RankingCard(
        board: value,
        circleName: circle.name,
        showChallenge: true,
        childName: name,
      );
    }
    final l10n = AppLocalizations.of(context);
    return LoadablePanel(
      title: l10n.familyRankTitle,
      subtitle: circle.name,
      value: board ?? const Loadable<Never>(),
      onRetry: () =>
          context.read<FamilyCubit>().fetchBoard(child.id, circle.id),
      builder: (_) => const [],
    );
  }

  Widget _badges(BuildContext context, ChildData data, String name) {
    final l10n = AppLocalizations.of(context);
    final journey = data.journey.data;
    final awards = data.awards.data ?? const <Award>[];
    final earned = journey?.badges.where((b) => b.earned).length ?? 0;
    return JourneyPanel(
      title: l10n.familyBadgesTitle(name),
      subtitle: journey == null
          ? null
          : l10n.familyBadgesCount(earned, journey.badges.length),
      children: [
        if (journey != null) TreasuryGrid(badges: journey.badges),
        if (awards.isNotEmpty) ...[
          const SizedBox(height: DarbSpace.md),
          Text(
            l10n.familyAwardsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final award in awards) _AwardRow(award: award),
        ],
        if (data.awards.failed)
          RetryNote(
            onRetry: () =>
                context.read<FamilyCubit>().fetch(child.id, ChildPart.awards),
          ),
      ],
    );
  }
}

/// This week and the three before it.
List<AttendanceEntry> _lastWeeks(List<AttendanceEntry> rows) {
  final today = familyClock();
  final from = isoDay(
    DateTime(today.year, today.month, today.day - (today.weekday - 1) - 21),
  );
  return [
    for (final row in rows)
      if (row.date.compareTo(from) >= 0) row,
  ]..sort((a, b) => '${b.date} ${b.start}'.compareTo('${a.date} ${a.start}'));
}

/// Title, a status that wraps below it, and quiet lines underneath.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.title,
    this.pill,
    this.lines = const [],
    this.action,
  });

  final String title;
  final Widget? pill;
  final List<String> lines;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = AppThemeTokens.of(context).muted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DarbSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: DarbSpace.xs,
            runSpacing: DarbSpace.xxs,
            children: [
              Text(title, style: text.titleSmall),
              ?pill,
            ],
          ),
          for (final line in lines)
            Text(line, style: text.bodySmall?.copyWith(color: muted)),
          if (action != null)
            Align(alignment: AlignmentDirectional.centerStart, child: action),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});

  final ChildGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = goal.isPast(isoDay(familyClock())) ? 'OVERDUE' : goal.status;
    final date = goal.completed ? goal.completedDate : goal.dueDate;
    return _Entry(
      title: isolateName(context, goal.title),
      pill: StatusPill(
        label: statusLabel(l10n, status),
        tone: toneForStatus(status),
      ),
      lines: [
        if (date != null)
          goal.completed
              ? l10n.familyGoalDone(shortDate(context, date))
              : l10n.familyGoalDue(shortDate(context, date)),
      ],
    );
  }
}

class _RecitationRow extends StatelessWidget {
  const _RecitationRow({required this.entry, required this.childName});

  final Recitation entry;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grade = entry.grade;
    final status = entry.waiting ? 'AWAITING_TEACHER' : grade;
    return _Entry(
      title: l10n.familySurahAyat(
        surahName(entry.surah, l10n.localeName),
        entry.ayahFrom,
        entry.ayahTo,
      ),
      pill: status == null
          ? null
          : StatusPill(
              label: entry.waiting
                  ? l10n.familyWaiting
                  : enumLabel(l10n, status),
              tone: toneForStatus(status),
            ),
      lines: [
        shortDate(context, entry.date),
        if (entry.selfReported && !entry.verified)
          l10n.familyLoggedBy(childName),
        if (entry.teacherNotes case final notes?)
          l10n.familyTeacherNote(isolateName(context, notes)),
      ],
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.record, required this.onExcuse});

  final AttendanceEntry record;
  final VoidCallback onExcuse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final away = record.status == 'ABSENT' || record.status == 'EXCUSED';
    final date = shortDate(context, record.date);
    return _Entry(
      title: date,
      pill: StatusPill(
        label: attendanceStatusLabel(l10n, record.status),
        tone: attendanceStatusTone(record.status),
        icon: attendanceStatusIcon(record.status),
      ),
      lines: [
        if (record.circleName.isNotEmpty)
          isolateName(context, record.circleName),
        if (away && record.absenceReason != null)
          l10n.familyReason(absenceReasonLabel(l10n, record.absenceReason!)),
        if (record.status == 'EXCUSED' && record.excusedByFamily)
          l10n.familyExcusedByFamily,
      ],
      action: record.canExcuse
          ? OutlinedButton(
              onPressed: onExcuse,
              child: Text(l10n.familyExcuseTitle),
            )
          : null,
    );
  }
}

class _AwardRow extends StatelessWidget {
  const _AwardRow({required this.award});

  final Award award;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = 'AWARD_${award.type}';
    final title = isolateName(context, award.title);
    return InkWell(
      onTap: () => showAwardViewer(context, code: code, name: award.title),
      borderRadius: BorderRadius.circular(DarbRadius.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DarbSpace.xs),
        child: Row(
          children: [
            TreasureThumb(code: code, size: 56),
            const SizedBox(width: DarbSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(
                    achievementTypeLabel(l10n, award.type),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
