import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../../family/presentation/family_cubit.dart';
import '../../family/presentation/family_widgets.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../data/staff_repository.dart';

/// Replaced by tests, so that "today" does not depend on the real date.
DateTime Function() staffClock = DateTime.now;

/// The active students of [circleId] with a record on [day]; null until both
/// are loaded. Without enrollments, any record of that day counts.
int? recordedOn(
  String day,
  String circleId,
  Iterable<StaffEnrollment>? active,
  List<RosterRecord>? records,
) {
  if (records == null) return null;
  final members = active == null
      ? null
      : {
          for (final e in active)
            if (e.circleId == circleId) e.id,
        };
  return {
    for (final r in records)
      if (r.date == day && (members?.contains(r.enrollmentId) ?? true))
        r.enrollmentId,
  }.length;
}

/// One circle today: how far attendance is, and the button to take it.
class TodayCircleRow extends StatelessWidget {
  const TodayCircleRow({
    required this.circle,
    required this.students,
    required this.recorded,
    required this.onTake,
    required this.onRetry,
    this.primary = true,
    super.key,
  });

  final StaffCircle circle;

  /// Null until the enrollments are here.
  final int? students;

  /// How many active students have a record today.
  final Loadable<int> recorded;
  final VoidCallback onTake;
  final VoidCallback onRetry;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    final done = recorded.data;
    final total = students;
    // Complete only when every active student has a record.
    final complete =
        done != null && total != null && total > 0 && done >= total;
    final partial = done != null && done > 0 && !complete;
    return Padding(
      padding: const EdgeInsets.only(bottom: DarbSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(isolateName(context, circle.name), style: text.titleSmall),
          Text(
            [
              if (circle.start.isNotEmpty) '\u2066${circle.start}\u2069',
              if (total != null) l10n.staffStudentCount(total),
            ].join(' · '),
            style: text.bodySmall?.copyWith(color: tokens.muted),
          ),
          if (recorded.failed)
            RetryNote(onRetry: onRetry)
          else if (done != null) ...[
            const SizedBox(height: DarbSpace.xxs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(
                label: done == 0
                    ? l10n.staffAttendanceOpen
                    : total == null
                    ? l10n.staffAttendanceSome(done)
                    : complete
                    ? l10n.staffAttendanceTaken(done, total)
                    : l10n.staffAttendancePartial(done, total),
                tone: complete ? StatusTone.success : StatusTone.warning,
                icon: complete
                    ? Icons.check
                    : partial
                    ? Icons.timelapse
                    : Icons.circle_outlined,
              ),
            ),
          ],
          const SizedBox(height: DarbSpace.xs),
          _button(l10n, complete: complete, partial: partial),
        ],
      ),
    );
  }

  Widget _button(
    AppLocalizations l10n, {
    required bool complete,
    required bool partial,
  }) {
    final label = Text(
      complete
          ? l10n.staffViewAttendance
          : partial
          ? l10n.staffFinishAttendance
          : l10n.homeTakeAttendance,
      textAlign: TextAlign.center,
    );
    const icon = Icon(Icons.how_to_reg_outlined);
    if (complete) {
      return TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: onTake,
        child: label,
      );
    }
    return primary
        ? FilledButton.icon(onPressed: onTake, icon: icon, label: label)
        : OutlinedButton.icon(onPressed: onTake, icon: icon, label: label);
  }
}

/// This week's challenge and the three with the most points.
class CircleWeekPanel extends StatelessWidget {
  const CircleWeekPanel({
    required this.circle,
    required this.week,
    required this.onRetry,
    super.key,
  });

  final StaffCircle circle;
  final Loadable<CircleWeek> week;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tokens = AppThemeTokens.of(context);
    return LoadablePanel<CircleWeek>(
      title: isolateName(context, circle.name),
      subtitle: l10n.staffThisWeek,
      value: week,
      onRetry: onRetry,
      builder: (data) => [
        if (data.target > 0) ...[
          Text(l10n.journeyChallenge, style: text.titleSmall),
          const SizedBox(height: DarbSpace.xs),
          JourneyBar(value: data.current / data.target),
          const SizedBox(height: DarbSpace.xxs),
          Text(l10n.journeyChallengeProgress(data.current, data.target)),
          if (data.completed)
            Text(
              l10n.staffChallengeDone,
              style: text.bodyMedium?.copyWith(color: tokens.success),
            ),
          const SizedBox(height: DarbSpace.sm),
        ],
        if (data.top.isEmpty)
          Text(
            l10n.staffNoPoints,
            style: text.bodyMedium?.copyWith(color: tokens.muted),
          )
        else
          for (final entry in data.top)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: DarbSpace.xxs),
                child: Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 28),
                      child: Text(
                        '${entry.rank}',
                        style: text.titleMedium?.copyWith(
                          color: tokens.goldInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: DarbSpace.xs),
                    Expanded(child: Text(isolateName(context, entry.name))),
                    const SizedBox(width: DarbSpace.xs),
                    Text(
                      l10n.journeyPoints(entry.points),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
