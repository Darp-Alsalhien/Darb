import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme_tokens.dart';
import '../../../../core/ui/darb_card.dart';
import '../../../../core/ui/darb_metrics.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/encouragement.dart';
import '../../domain/entities/journey.dart';
import '../../domain/entities/leaderboard.dart';
import '../../../treasury/presentation/treasure_labels.dart';
import '../../../treasury/presentation/treasure_thumb.dart';
import '../../../treasury/presentation/treasure_viewer.dart';
import '../journey_labels.dart';
import 'living_path_view.dart';

/// "12 of 30 juz" above the path.
class PathCard extends StatelessWidget {
  const PathCard({
    required this.journey,
    this.aspectRatio = 0.8,
    this.onTap,
    super.key,
  });

  final Journey journey;
  final double aspectRatio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final count = l10n.journeyJuzCount(journey.memorizedJuz, journey.totalJuz);
    return DarbCard(
      onTap: onTap,
      padding: const EdgeInsets.all(DarbSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(DarbSpace.xs),
            child: Row(
              children: [
                Expanded(child: Text(count, style: text.headlineSmall)),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right,
                    color: AppThemeTokens.of(context).muted,
                  ),
              ],
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: LivingPathView(
                memorizedJuz: journey.memorizedJuz,
                semanticsLabel: count,
                world: journey.pathWorld,
                streak: journey.currentStreak,
                aspectRatio: aspectRatio,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Title above free content, in the shared card surface.
class JourneyPanel extends StatelessWidget {
  const JourneyPanel({
    required this.title,
    required this.children,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = AppThemeTokens.of(context).muted;
    return DarbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          const SizedBox(height: DarbSpace.sm),
          ...children,
        ],
      ),
    );
  }
}

/// Nearest goal, otherwise logging a recitation; explains a missing circle.
class NextStepCard extends StatelessWidget {
  const NextStepCard({
    required this.journey,
    required this.onOpenGoals,
    required this.onLog,
    required this.onJoin,
    super.key,
  });

  final Journey journey;
  final VoidCallback onOpenGoals;
  final VoidCallback onLog;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = AppThemeTokens.of(context).muted;
    final goal = journey.nextGoal;
    final (
      String title,
      String body,
      String action,
      VoidCallback onPressed,
    ) = journey.circles.isEmpty
        ? (
            l10n.journeyNoCircleTitle,
            l10n.journeyNoCircleBody,
            l10n.journeyNoCircleAction,
            onJoin,
          )
        : goal != null
        ? (
            goal.title,
            goal.dueDate == null
                ? l10n.journeyGoalNoDate
                : l10n.journeyGoalDue(shortDate(context, goal.dueDate!)),
            l10n.viewGoals,
            onOpenGoals,
          )
        : (
            l10n.journeyLogTitle,
            l10n.journeyLogBody,
            l10n.journeyLogAction,
            onLog,
          );
    return JourneyPanel(
      title: l10n.journeyNextStep,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: DarbSpace.xxs),
        Text(body, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
        const SizedBox(height: DarbSpace.sm),
        FilledButton(
          onPressed: onPressed,
          child: Text(action, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// Streak, level and this week's points.
class JourneyStats extends StatelessWidget {
  const JourneyStats({required this.journey, super.key});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = [
      (
        Icons.local_fire_department_outlined,
        '${journey.currentStreak}',
        l10n.journeyStreakLabel,
      ),
      (Icons.trending_up, '${journey.level.number}', l10n.journeyLevelLabel),
      (
        Icons.stars_outlined,
        '${journey.week.points}',
        l10n.journeyWeekPointsLabel,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        if (constraints.maxWidth < 330 || scale > 1.15) {
          return DarbCard(
            child: Column(
              children: [
                for (final (icon, value, label) in stats)
                  _StatRow(icon: icon, value: value, label: label),
              ],
            ),
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: DarbSpace.xs),
                Expanded(
                  child: _StatTile(
                    icon: stats[i].$1,
                    value: stats[i].$2,
                    label: stats[i].$3,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    return DarbCard(
      padding: const EdgeInsets.all(DarbSpace.sm),
      child: MergeSemantics(
        child: Column(
          children: [
            Icon(icon, color: tokens.goldInk),
            Text(value, style: text.headlineSmall),
            Text(
              label,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: tokens.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DarbSpace.xxs),
        child: Row(
          children: [
            Icon(icon, color: tokens.goldInk),
            const SizedBox(width: DarbSpace.sm),
            Expanded(child: Text(label, style: text.bodyMedium)),
            const SizedBox(width: DarbSpace.sm),
            Text(value, style: text.titleLarge),
          ],
        ),
      ),
    );
  }
}

/// Top three and the student's own place. Never shows who is last.
class RankingCard extends StatelessWidget {
  const RankingCard({
    required this.board,
    required this.circleName,
    this.showChallenge = false,
    this.childName,
    super.key,
  });

  /// Set when a parent reads about their child: third person throughout.
  final String? childName;

  final Leaderboard board;
  final String circleName;
  final bool showChallenge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = AppThemeTokens.of(context);
    final me = board.me;
    final inTop = board.top.any((e) => e.isMe);
    final challenge = board.challenge;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: tokens.muted);
    return JourneyPanel(
      title: childName == null ? l10n.journeyRanking : l10n.familyRankTitle,
      subtitle: circleName,
      children: [
        if (board.top.isEmpty)
          Text(
            childName == null ? l10n.journeyRankingEmpty : l10n.familyRankEmpty,
            style: muted,
          )
        else
          for (final entry in board.top)
            _RankRow(
              rank: entry.rank,
              name: entry.isMe && childName == null
                  ? l10n.journeyYou(isolateName(context, entry.displayName))
                  : isolateName(context, entry.displayName),
              points: entry.points,
              mine: entry.isMe,
            ),
        if (me != null && !inTop) ...[
          const Divider(),
          _RankRow(
            rank: me.rank,
            name: childName == null
                ? l10n.journeyYourPlace
                : l10n.familyRankPlace(childName!),
            points: me.points,
            mine: true,
          ),
        ],
        if (me == null && board.top.isNotEmpty) ...[
          const SizedBox(height: DarbSpace.xs),
          Text(
            childName == null
                ? l10n.journeyRankingUnranked
                : l10n.familyRankNone(childName!),
            style: muted,
          ),
        ],
        if (showChallenge && challenge.targetPoints > 0) ...[
          const Divider(height: DarbSpace.lg),
          Text(l10n.journeyChallenge, style: theme.textTheme.titleSmall),
          const SizedBox(height: DarbSpace.xs),
          JourneyBar(value: challenge.currentPoints / challenge.targetPoints),
          const SizedBox(height: DarbSpace.xxs),
          Text(
            l10n.journeyChallengeProgress(
              challenge.currentPoints,
              challenge.targetPoints,
            ),
            style: theme.textTheme.bodyMedium,
          ),
          if (challenge.completed)
            Text(
              childName == null
                  ? l10n.journeyChallengeDone
                  : l10n.familyChallengeDone,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.success,
              ),
            ),
        ],
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.name,
    required this.points,
    required this.mine,
  });

  final int rank;
  final String name;
  final int points;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DarbSpace.xs,
          vertical: DarbSpace.xs,
        ),
        decoration: mine
            ? BoxDecoration(
                color: tokens.sunken,
                borderRadius: BorderRadius.circular(DarbRadius.control),
              )
            : null,
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28),
              child: Text(
                '$rank',
                style: text.titleMedium?.copyWith(color: tokens.goldInk),
              ),
            ),
            const SizedBox(width: DarbSpace.xs),
            Expanded(
              child: Text(
                name,
                style: mine
                    ? text.titleSmall
                    : text.bodyMedium?.copyWith(color: tokens.ink),
              ),
            ),
            const SizedBox(width: DarbSpace.xs),
            Text(l10n.journeyPoints(points), style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class JourneyBar extends StatelessWidget {
  const JourneyBar({required this.value, super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: value.isFinite ? value.clamp(0, 1).toDouble() : 0,
        minHeight: 8,
        borderRadius: BorderRadius.circular(DarbRadius.pill),
        backgroundColor: tokens.sunken,
        color: tokens.gold,
      ),
    );
  }
}

class EncouragementCard extends StatelessWidget {
  const EncouragementCard({required this.encouragement, super.key});

  final Encouragement encouragement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final at = encouragement.createdAt;
    final from = l10n.journeyEncouragementFrom(
      isolateName(context, encouragement.parentName),
    );
    return JourneyPanel(
      title: l10n.journeyEncouragement,
      children: [
        Text(
          encouragementText(l10n, encouragement.code),
          style: text.titleLarge,
        ),
        const SizedBox(height: DarbSpace.xxs),
        Text(
          at == null
              ? from
              : '$from · ${shortDate(context, at.toIso8601String())}',
          style: text.bodySmall?.copyWith(color: tokens.muted),
        ),
      ],
    );
  }
}

/// One badge with its progress towards the target.
class BadgeRow extends StatelessWidget {
  const BadgeRow({required this.badge, super.key});

  final JourneyBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final info = badgeInfo(l10n, badge.code);
    final done = badge.progress.clamp(0, badge.target);
    return MergeSemantics(
      child: InkWell(
        onTap: () => showTreasureViewer(context, badge),
        borderRadius: BorderRadius.circular(DarbRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DarbSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TreasureThumb(
                code: badge.code,
                size: 64,
                earned: badge.earned,
                progress: badge.progress,
                target: badge.target,
              ),
              const SizedBox(width: DarbSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(info.name, style: text.titleSmall),
                    if (info.how.isNotEmpty)
                      Text(
                        info.how,
                        style: text.bodySmall?.copyWith(color: tokens.muted),
                      ),
                    const SizedBox(height: DarbSpace.xxs),
                    if (badge.earned)
                      Text(
                        l10n.journeyBadgeEarned,
                        style: text.bodySmall?.copyWith(color: tokens.success),
                      )
                    else ...[
                      JourneyBar(
                        value: badge.target == 0 ? 0 : done / badge.target,
                      ),
                      Text(
                        l10n.stepOf(done, badge.target),
                        style: text.bodySmall,
                      ),
                      Text(
                        treasureNext(l10n, badge),
                        style: text.bodySmall?.copyWith(color: tokens.goldInk),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
