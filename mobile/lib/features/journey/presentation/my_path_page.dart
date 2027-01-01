import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_feedback.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../workspace/presentation/workspace_cubit.dart';
import '../../workspace/presentation/workspace_state.dart';
import '../../treasury/presentation/treasury_grid.dart';
import 'journey_cubit.dart';
import 'journey_scope.dart';
import 'student_home_section.dart';
import 'widgets/journey_cards.dart';
import 'widgets/week_chart.dart';
import 'widgets/world_picker.dart';

/// `/journey`: the student's whole path.
class MyPathPage extends StatelessWidget {
  const MyPathPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      builder: (context, workspace) {
        final studentId = workspace.mapOrNull(
          ready: (s) => s.profile?.studentId,
        );
        return LanternPage(
          title: l10n.navMyPath,
          child: studentId == null || studentId.isEmpty
              ? workspace.maybeWhen(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(DarbSpace.pageGutter),
                    child: DarbSkeletonList(rows: 4),
                  ),
                  orElse: () => DarbMessagePane(
                    icon: Icons.route_outlined,
                    title: l10n.journeyNoCircleTitle,
                    body: l10n.journeyNoCircleBody,
                    actionLabel: l10n.journeyNoCircleAction,
                    onAction: () => context.push('/join'),
                  ),
                )
              : JourneyScope(
                  studentId: studentId,
                  builder: (context, state) => switch (state) {
                    JourneyLoading() => const Padding(
                      padding: EdgeInsets.all(DarbSpace.pageGutter),
                      child: DarbSkeletonList(rows: 4),
                    ),
                    JourneyError(:final message) => ListView(
                      padding: const EdgeInsets.all(DarbSpace.pageGutter),
                      children: [JourneyErrorCard(message: message)],
                    ),
                    JourneyReady() => _MyPath(state: state),
                  },
                ),
        );
      },
    );
  }
}

class _MyPath extends StatelessWidget {
  const _MyPath({required this.state});

  final JourneyReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final journey = state.journey;
    final level = journey.level;
    const gap = SizedBox(height: DarbSpace.md);
    final sections = <Widget>[
      PathCard(journey: journey),
      JourneyPanel(
        title: l10n.worldPickerTitle,
        subtitle: l10n.worldPickerHint,
        children: [
          WorldPicker(
            value: journey.pathWorld,
            onChanged: (world) async {
              final messenger = ScaffoldMessenger.of(context);
              final error = await context.read<JourneyCubit>().chooseWorld(
                world,
              );
              if (error != null) {
                messenger.showSnackBar(SnackBar(content: Text(error)));
              }
            },
          ),
        ],
      ),
      JourneyPanel(
        title: l10n.journeyLevel(level.number),
        subtitle: l10n.journeyTotalPoints(journey.totalPoints),
        children: [
          JourneyBar(
            value: level.pointsForNext == 0
                ? 0
                : level.pointsInLevel / level.pointsForNext,
          ),
          const SizedBox(height: DarbSpace.xxs),
          Text(
            l10n.journeyLevelProgress(
              level.pointsInLevel,
              level.pointsForNext,
              level.number + 1,
            ),
            style: text.bodyMedium,
          ),
        ],
      ),
      JourneyStats(journey: journey),
      JourneyPanel(
        title: l10n.journeyChartTitle,
        children: [WeekChart(history: journey.history)],
      ),
      for (final circle in journey.circles)
        if (state.leaderboards[circle.id] case final board?)
          RankingCard(
            board: board,
            circleName: circle.name,
            showChallenge: true,
          ),
      JourneyPanel(
        title: l10n.treasuryTitle,
        children: [TreasuryGrid(badges: journey.badges)],
      ),
      JourneyPanel(
        title: l10n.pointsHowTitle,
        children: [
          for (final rule in [
            l10n.pointsRuleAttendance,
            l10n.pointsRuleRecitation,
            l10n.pointsRuleBestPerDay,
            l10n.pointsRuleSelfLogged,
            l10n.pointsRuleGoal,
            l10n.pointsRuleLevel,
            l10n.pointsRuleStreak,
            l10n.pointsRuleWeek,
            l10n.pointsRuleChallenge,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: DarbSpace.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      '•  ',
                      style: text.bodyMedium?.copyWith(color: tokens.goldInk),
                    ),
                  ),
                  Expanded(child: Text(rule, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    ];
    return RefreshIndicator(
      color: tokens.lantern,
      onRefresh: () => context.read<JourneyCubit>().load(),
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
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) gap,
              sections[i],
            ],
          ],
        ),
      ),
    );
  }
}
