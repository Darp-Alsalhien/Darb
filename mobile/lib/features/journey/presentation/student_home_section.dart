import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/darb_card.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/journey.dart';
import 'journey_cubit.dart';
import 'journey_scope.dart';
import 'widgets/journey_cards.dart';

/// The student's part of the home page.
class StudentHomeSection extends StatelessWidget {
  const StudentHomeSection({required this.studentId, super.key});

  final String studentId;

  @override
  Widget build(BuildContext context) {
    return JourneyScope(
      studentId: studentId,
      builder: (context, state) => switch (state) {
        JourneyLoading() => const Padding(
          padding: EdgeInsets.all(DarbSpace.xl),
          child: Center(child: NuqtaLoader()),
        ),
        JourneyError(:final message) => JourneyErrorCard(message: message),
        JourneyReady() => _Ready(state: state),
      },
    );
  }
}

class JourneyErrorCard extends StatelessWidget {
  const JourneyErrorCard({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.loadFailed, style: Theme.of(context).textTheme.titleSmall),
          Text(message),
          const SizedBox(height: DarbSpace.xs),
          TextButton(
            onPressed: () => context.read<JourneyCubit>().load(),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state});

  final JourneyReady state;

  Future<void> _open(BuildContext context, String path) async {
    final cubit = context.read<JourneyCubit>();
    await context.push(path);
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final journey = state.journey;
    CircleRef? ranked;
    for (final circle in journey.circles) {
      if (state.leaderboards.containsKey(circle.id)) {
        ranked = circle;
        break;
      }
    }
    final byCode = {for (final b in journey.badges) b.code: b};
    // The newest three first.
    final earned = [
      for (final code in state.earnedOrder.reversed)
        if (byCode[code] case final badge? when badge.earned) badge,
    ];
    final shown = earned.isNotEmpty
        ? earned.take(3).toList()
        : journey.badges.take(1).toList();
    const gap = SizedBox(height: DarbSpace.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PathCard(
          journey: journey,
          aspectRatio: 0.95,
          onTap: () => context.go('/journey'),
        ),
        gap,
        NextStepCard(
          journey: journey,
          onOpenGoals: () =>
              _open(context, '/goals/student/${journey.studentId}'),
          onLog: () => _open(context, '/progress/new'),
          onJoin: () => _open(context, '/join'),
        ),
        gap,
        JourneyStats(journey: journey),
        if (ranked != null) ...[
          gap,
          RankingCard(
            board: state.leaderboards[ranked.id]!,
            circleName: ranked.name,
          ),
        ],
        if (state.encouragements.isNotEmpty) ...[
          gap,
          EncouragementCard(encouragement: state.encouragements.first),
        ],
        if (shown.isNotEmpty) ...[
          gap,
          JourneyPanel(
            title: earned.isEmpty
                ? l10n.journeyFirstBadge
                : l10n.journeyYourBadges,
            children: [for (final badge in shown) BadgeRow(badge: badge)],
          ),
        ],
      ],
    );
  }
}
