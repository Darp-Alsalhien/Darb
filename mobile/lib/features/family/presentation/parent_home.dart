import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/domain/entities/journey.dart';
import '../../journey/domain/repositories/journey_repository.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../../journey/presentation/widgets/living_path_view.dart';
import '../data/family_repository.dart';
import '../domain/attention.dart';
import '../domain/family_models.dart';
import 'encourage_sheet.dart';
import 'excuse_sheet.dart';
import 'family_cubit.dart';
import 'family_widgets.dart';

/// The parent's home: each child, what is worth attention, a kind word.
class ParentHome extends StatelessWidget {
  const ParentHome({required this.header, required this.footer, super.key});

  /// Greeting above and other areas below; they scroll with the children.
  final List<Widget> header;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          FamilyCubit(getIt<FamilyRepository>(), getIt<JourneyRepository>())
            ..load(),
      child: BlocBuilder<FamilyCubit, FamilyState>(
        builder: (context, state) {
          final tokens = AppThemeTokens.of(context);
          return RefreshIndicator(
            color: tokens.lantern,
            onRefresh: () => context.read<FamilyCubit>().load(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.fromSTEB(
                DarbSpace.pageGutter,
                DarbSpace.xs,
                DarbSpace.pageGutter,
                DarbSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...header,
                  const SizedBox(height: DarbSpace.md),
                  ..._content(context, state),
                  const SizedBox(height: DarbSpace.md),
                  ...footer,
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, FamilyState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FamilyCubit>();
    final children = state.children.data;
    if (children == null) {
      return [
        state.children.failed
            ? DarbCard(
                child: RetryNote(
                  message: l10n.familyChildrenFailed,
                  onRetry: cubit.load,
                ),
              )
            : const Padding(
                padding: EdgeInsets.all(DarbSpace.xl),
                child: Center(child: NuqtaLoader()),
              ),
      ];
    }
    if (children.isEmpty) return const [_NoChild()];
    const gap = SizedBox(height: DarbSpace.md);
    return [
      if (state.children.failed)
        DarbCard(
          child: RetryNote(
            message: l10n.familyChildrenFailed,
            onRetry: cubit.load,
          ),
        ),
      Semantics(
        header: true,
        child: Text(
          l10n.familyWeekTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      for (final child in children) ...[
        gap,
        ChildCard(
          child: child,
          data: state.of(child.id),
          wide: children.length == 1,
        ),
      ],
      ..._attention(context, state, children),
      gap,
      JourneyPanel(
        title: l10n.familyKindWordTitle,
        subtitle: l10n.familyKindWordHint,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: DarbSpace.xs),
            FilledButton.tonalIcon(
              onPressed: () => showEncourageSheet(
                context,
                childId: child.id,
                childName: child.name,
              ),
              icon: const Icon(Icons.favorite_outline),
              label: Text(
                l10n.familyEncourage(isolateName(context, child.name)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    ];
  }

  List<Widget> _attention(
    BuildContext context,
    FamilyState state,
    List<Child> children,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final cubit = context.read<FamilyCubit>();
    final today = familyClock();
    final rows = <Widget>[];
    for (final child in children) {
      final data = state.of(child.id);
      final name = isolateName(context, child.name);
      final items = attentionFor(
        today: today,
        week: data.journey.data?.week,
        attendance: data.attendance.data,
        goals: data.goals.data,
      );
      for (final item in items) {
        final goal = item.goal;
        final title = goal == null ? '' : isolateName(context, goal.title);
        final due = goal?.dueDate == null
            ? null
            : shortDate(context, goal!.dueDate!);
        rows.add(switch (item.kind) {
          AttentionKind.absence => _AttentionRow(
            icon: Icons.event_busy_outlined,
            text: l10n.familyAttentionAbsence(
              name,
              shortDate(context, item.record!.date),
            ),
            action: l10n.familyExcuseTitle,
            onAction: () async {
              final sent = await showExcuseSheet(
                context,
                childName: child.name,
                record: item.record!,
              );
              if (sent && !cubit.isClosed) await cubit.load();
            },
          ),
          // Already sent: calm, and no second excuse can be sent from here.
          AttentionKind.excuseWaiting => _AttentionRow(
            icon: Icons.hourglass_empty_outlined,
            color: tokens.info,
            text: l10n.familyExcuseWaiting(
              name,
              shortDate(context, item.record!.date),
            ),
            action: l10n.familyAttentionViewWeek,
            onAction: () => openChild(context, child.id),
          ),
          AttentionKind.noneAttended => _AttentionRow(
            icon: Icons.calendar_today_outlined,
            text: l10n.familyAttentionNoneAttended(name),
            action: l10n.familyAttentionViewWeek,
            onAction: () => openChild(context, child.id),
          ),
          AttentionKind.goalSoon => _AttentionRow(
            icon: Icons.flag_outlined,
            text: l10n.familyAttentionGoalSoon(name, title, due!),
            action: l10n.viewGoals,
            onAction: () => openChild(context, child.id),
          ),
          AttentionKind.goalPast => _AttentionRow(
            icon: Icons.flag_outlined,
            text: due == null
                ? l10n.familyAttentionGoalOpen(name, title)
                : l10n.familyAttentionGoalPast(name, title, due),
            action: l10n.viewGoals,
            onAction: () => openChild(context, child.id),
          ),
        });
      }
      final failed = [
        if (data.journey.failed) ChildPart.journey,
        if (data.attendance.failed) ChildPart.attendance,
        if (data.goals.failed) ChildPart.goals,
      ];
      if (failed.isNotEmpty) {
        rows.add(
          _AttentionRow(
            icon: Icons.cloud_off_outlined,
            text: l10n.familyCheckFailed(name),
            action: l10n.retry,
            onAction: () {
              for (final part in failed) {
                cubit.fetch(child.id, part);
              }
            },
          ),
        );
      }
    }
    if (rows.isEmpty) return const [];
    return [
      const SizedBox(height: DarbSpace.md),
      JourneyPanel(title: l10n.familyAttentionTitle, children: rows),
    ];
  }
}

/// Opens one child and refreshes the overview on the way back.
Future<void> openChild(BuildContext context, String id) async {
  final cubit = context.read<FamilyCubit>();
  await context.push('/family/$id');
  if (!cubit.isClosed) await cubit.load();
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
    this.color,
  });

  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onAction;

  /// The icon colour; gold when not given.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DarbSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? tokens.goldInk),
          const SizedBox(width: DarbSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: Theme.of(context).textTheme.bodyMedium),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  onPressed: onAction,
                  child: Text(action),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Name, juz and a still path, then streak, points and attendance.
class ChildCard extends StatelessWidget {
  const ChildCard({
    required this.child,
    required this.data,
    this.wide = false,
    super.key,
  });

  final Child child;
  final ChildData data;

  /// An only child gets the path across the whole card.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final cubit = context.read<FamilyCubit>();
    final journey = data.journey.data;
    final juz = l10n.journeyJuzCount(
      journey?.memorizedJuz ?? child.memorizedJuz,
      journey?.totalJuz ?? 30,
    );
    final name = isolateName(context, child.name);
    // Large text leaves no room for a picture beside the name.
    final roomy = MediaQuery.textScalerOf(context).scale(14) / 14 <= 1.15;
    final full = wide || !roomy;

    Widget path(Journey journey, double ratio) => ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DarbRadius.control),
        child: LivingPathView(
          memorizedJuz: journey.memorizedJuz,
          semanticsLabel: juz,
          world: journey.pathWorld,
          streak: journey.currentStreak,
          aspectRatio: ratio,
          preview: true,
        ),
      ),
    );

    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!full && journey != null) ...[
          SizedBox(width: 88, child: path(journey, 0.9)),
          const SizedBox(width: DarbSpace.sm),
        ] else if (roomy) ...[
          DarbAvatar(name: child.name, size: 40),
          const SizedBox(width: DarbSpace.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: text.titleLarge),
              Text(juz, style: text.bodyMedium?.copyWith(color: tokens.muted)),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: tokens.muted),
      ],
    );

    return Semantics(
      container: true,
      child: DarbCard(
        onTap: () => openChild(context, child.id),
        padding: const EdgeInsets.all(DarbSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            const SizedBox(height: DarbSpace.sm),
            if (full && journey != null) ...[
              path(journey, 1.6),
              const SizedBox(height: DarbSpace.sm),
            ],
            if (data.journey.failed)
              RetryNote(
                message: l10n.familyWeekFailed(name),
                onRetry: () => cubit.fetch(child.id, ChildPart.journey),
              ),
            if (journey != null)
              FigureRow(
                figures: [
                  Figure(
                    label: l10n.journeyStreakLabel,
                    value: '${journey.currentStreak}',
                  ),
                  Figure(
                    label: l10n.journeyWeekPointsLabel,
                    value: '${journey.week.points}',
                  ),
                  attendanceFigure(l10n, journey.week),
                ],
              )
            else if (!data.journey.failed)
              const Padding(
                padding: EdgeInsets.all(DarbSpace.sm),
                child: Center(child: NuqtaLoader()),
              ),
          ],
        ),
      ),
    );
  }
}

/// "2 of 3" this week; a dash while nothing has been recorded.
Figure attendanceFigure(AppLocalizations l10n, JourneyWeek week) => Figure(
  label: l10n.familyAttendedLabel,
  value: week.sessionsScheduled > 0
      ? l10n.familyAttendedValue(week.sessionsAttended, week.sessionsScheduled)
      : '—',
);

class _NoChild extends StatelessWidget {
  const _NoChild();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final cubit = context.read<FamilyCubit>();
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.family_restroom_outlined, size: 48, color: tokens.goldInk),
          const SizedBox(height: DarbSpace.sm),
          Semantics(
            header: true,
            child: Text(
              l10n.familyNoChildTitle,
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: DarbSpace.xs),
          Text(
            l10n.familyNoChildBody,
            style: text.bodyMedium?.copyWith(color: tokens.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DarbSpace.md),
          FilledButton(
            onPressed: () async {
              await context.push('/join?role=PARENT');
              if (!cubit.isClosed) await cubit.load();
            },
            child: Text(l10n.familyNoChildAction, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
