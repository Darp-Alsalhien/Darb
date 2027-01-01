import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/quran/surahs.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/darb_status.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/presentation/attendance_labels.dart';
import '../../family/data/family_repository.dart';
import '../../family/domain/attention.dart';
import '../../family/domain/family_models.dart';
import '../../family/presentation/family_cubit.dart';
import '../../family/presentation/family_widgets.dart';
import '../../family/presentation/parent_home.dart';
import '../../journey/domain/repositories/journey_repository.dart';
import '../../journey/presentation/journey_labels.dart';
import '../../journey/presentation/widgets/journey_cards.dart';
import '../../treasury/presentation/treasure_thumb.dart';
import '../../treasury/presentation/treasure_viewer.dart';
import 'staff_widgets.dart';

const _parts = [
  ChildPart.journey,
  ChildPart.attendance,
  ChildPart.recitations,
  ChildPart.awards,
];

/// What staff see about one student: path, streak, latest recitations,
/// attendance and awards. Each section loads on its own.
class StaffStudentSections extends StatefulWidget {
  const StaffStudentSections({
    required this.studentId,
    this.mosqueId,
    this.canAward = false,
    super.key,
  });

  final String studentId;
  final String? mosqueId;
  final bool canAward;

  @override
  State<StaffStudentSections> createState() => _StaffStudentSectionsState();
}

class _StaffStudentSectionsState extends State<StaffStudentSections>
    with AutomaticKeepAliveClientMixin {
  /// Only `fetch` is used: the list of a parent's children is not for staff.
  late final _cubit = FamilyCubit(
    getIt<FamilyRepository>(),
    getIt<JourneyRepository>(),
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    for (final part in _parts) {
      _cubit.fetch(widget.studentId, part);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _award() async {
    await context.push(
      '/achievements/new?studentId=${widget.studentId}'
      '${widget.mosqueId == null ? '' : '&mosqueId=${widget.mosqueId}'}',
    );
    if (!_cubit.isClosed) {
      await _cubit.fetch(widget.studentId, ChildPart.awards);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: tokens.muted);
    return BlocBuilder<FamilyCubit, FamilyState>(
      bloc: _cubit,
      builder: (context, state) {
        final data = state.of(widget.studentId);
        final journey = data.journey.data;
        void retry(ChildPart part) => _cubit.fetch(widget.studentId, part);
        final sections = <Widget>[
          if (journey == null)
            LoadablePanel(
              title: l10n.staffPathTitle,
              value: data.journey,
              onRetry: () => retry(ChildPart.journey),
              builder: (_) => const [],
            )
          else ...[
            PathCard(journey: journey, aspectRatio: 1),
            JourneyStats(journey: journey),
            FigureRow(figures: [attendanceFigure(l10n, journey.week)]),
          ],
          LoadablePanel<List<Recitation>>(
            title: l10n.familyRecitationsTitle,
            value: data.recitations,
            onRetry: () => retry(ChildPart.recitations),
            isEmpty: (rows) => rows.isEmpty,
            empty: l10n.familyNoRecitations,
            builder: (rows) => [
              for (final entry in rows)
                _Line(
                  title: l10n.familySurahAyat(
                    surahName(entry.surah, l10n.localeName),
                    entry.ayahFrom,
                    entry.ayahTo,
                  ),
                  detail: shortDate(context, entry.date),
                  status: entry.waiting ? 'AWAITING_GRADE' : entry.grade,
                  label: entry.waiting
                      ? l10n.waitingForGrade
                      : entry.grade == null
                      ? null
                      : enumLabel(l10n, entry.grade!),
                  onTap: () => context.push('/dashboard/${entry.id}'),
                ),
            ],
          ),
          LoadablePanel<List<AttendanceEntry>>(
            title: l10n.familyAttendanceTitle,
            value: data.attendance,
            onRetry: () => retry(ChildPart.attendance),
            isEmpty: (rows) => _lastWeeks(rows).isEmpty,
            empty: l10n.familyNoAttendance,
            builder: (rows) => [
              for (final record in _lastWeeks(rows))
                _Line(
                  title: shortDate(context, record.date),
                  detail: isolateName(context, record.circleName),
                  status: record.status,
                  label: attendanceStatusLabel(l10n, record.status),
                ),
            ],
          ),
          JourneyPanel(
            title: l10n.familyAwardsTitle,
            children: [
              if (data.awards.failed)
                RetryNote(onRetry: () => retry(ChildPart.awards)),
              if (data.awards.data case final awards?) ...[
                if (awards.isEmpty) Text(l10n.staffNoAwards, style: muted),
                for (final award in awards)
                  InkWell(
                    onTap: () => showAwardViewer(
                      context,
                      code: 'AWARD_${award.type}',
                      name: award.title,
                    ),
                    borderRadius: BorderRadius.circular(DarbRadius.control),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: DarbSpace.xs,
                      ),
                      child: Row(
                        children: [
                          TreasureThumb(code: 'AWARD_${award.type}', size: 56),
                          const SizedBox(width: DarbSpace.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isolateName(context, award.title),
                                  style: text.titleSmall,
                                ),
                                Text(
                                  achievementTypeLabel(l10n, award.type),
                                  style: muted,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (widget.canAward) ...[
                const SizedBox(height: DarbSpace.xs),
                FilledButton.icon(
                  onPressed: _award,
                  icon: const Icon(Icons.workspace_premium_outlined),
                  label: Text(l10n.staffGiveAward, textAlign: TextAlign.center),
                ),
              ],
            ],
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, section) in sections.indexed) ...[
              if (i > 0) const SizedBox(height: DarbSpace.md),
              section,
            ],
          ],
        );
      },
    );
  }
}

/// This week and the three before it, newest first.
List<AttendanceEntry> _lastWeeks(List<AttendanceEntry> rows) {
  final today = staffClock();
  final from = isoDay(
    DateTime(today.year, today.month, today.day - (today.weekday - 1) - 21),
  );
  return [
    for (final row in rows)
      if (row.date.compareTo(from) >= 0) row,
  ]..sort((a, b) => b.date.compareTo(a.date));
}

class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.detail,
    this.status,
    this.label,
    this.onTap,
  });

  final String title;
  final String detail;
  final String? status;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DarbSpace.xxs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: DarbSpace.xs,
                runSpacing: DarbSpace.xxs,
                children: [
                  Text(title, style: text.titleSmall),
                  if (label != null)
                    StatusPill(
                      label: label!,
                      tone: toneForStatus(status ?? ''),
                    ),
                ],
              ),
              Text(
                detail,
                style: text.bodySmall?.copyWith(
                  color: AppThemeTokens.of(context).muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
