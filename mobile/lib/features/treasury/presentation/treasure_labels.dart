import '../../../core/l10n/enum_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../journey/domain/entities/journey.dart';
import '../../journey/presentation/journey_labels.dart';
import '../domain/treasure.dart';

/// The name of a badge or of an award type. Works for the student and for a
/// parent reading about their child.
String treasureName(AppLocalizations l10n, String code) {
  if (familyOf(code) == TreasureFamily.award) {
    return achievementTypeLabel(l10n, code.substring('AWARD_'.length));
  }
  return badgeInfo(l10n, code).name;
}

/// How it is earned; empty when the app does not know the code.
String treasureHow(AppLocalizations l10n, String code) =>
    familyOf(code) == TreasureFamily.award
    ? l10n.treasureAwarded
    : badgeInfo(l10n, code).how;

String familyName(AppLocalizations l10n, TreasureFamily family) =>
    switch (family) {
      TreasureFamily.voice => l10n.treasuryFamilyVoice,
      TreasureFamily.flame => l10n.treasuryFamilyFlame,
      TreasureFamily.craft => l10n.treasuryFamilyCraft,
      TreasureFamily.aim => l10n.treasuryFamilyAim,
      TreasureFamily.path => l10n.treasuryFamilyPath,
      TreasureFamily.heart => l10n.treasuryFamilyHeart,
      TreasureFamily.award || TreasureFamily.other => l10n.treasuryFamilyOther,
    };

/// What lights a locked badge: what comes next, never what is missing.
String treasureNext(AppLocalizations l10n, JourneyBadge badge) {
  final left = badge.target - badge.progress;
  if (badge.code == 'PERFECT_WEEK') return l10n.treasureNextPerfectWeek;
  if (badge.code == 'COMEBACK') return l10n.treasureNextComeback;
  if (left <= 0) return l10n.treasureNextUnknown;
  return switch (familyOf(badge.code)) {
    TreasureFamily.voice => l10n.treasureNextRecitations(left),
    TreasureFamily.flame => l10n.treasureNextStreak(left),
    TreasureFamily.craft => l10n.treasureNextExcellent(left),
    TreasureFamily.aim =>
      badge.code == 'GOALS_ON_TIME_5'
          ? l10n.treasureNextGoalsOnTime(left)
          : l10n.treasureNextGoals(left),
    TreasureFamily.path => l10n.treasureNextJuz(left),
    TreasureFamily.heart => l10n.treasureNextWeeks(left),
    TreasureFamily.award || TreasureFamily.other => l10n.treasureNextUnknown,
  };
}

/// Name, state and progress in one sentence for screen readers.
String treasureSemantics(AppLocalizations l10n, JourneyBadge badge) {
  final name = treasureName(l10n, badge.code);
  return badge.earned
      ? l10n.treasureSemanticsEarned(name)
      : l10n.treasureSemanticsLocked(
          name,
          badge.progress.clamp(0, badge.target),
          badge.target,
        );
}
