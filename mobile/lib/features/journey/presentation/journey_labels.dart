import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/encouragement.dart';

({String name, String how, IconData icon}) badgeInfo(
  AppLocalizations l10n,
  String code,
) {
  return switch (code) {
    'FIRST_RECITATION' => (
      name: l10n.badgeFirstRecitation,
      how: l10n.badgeFirstRecitationHow,
      icon: Icons.mic_none,
    ),
    'RECITATIONS_25' => (
      name: l10n.badgeRecitations25,
      how: l10n.badgeRecitations25How,
      icon: Icons.graphic_eq,
    ),
    'RECITATIONS_100' => (
      name: l10n.badgeRecitations100,
      how: l10n.badgeRecitations100How,
      icon: Icons.notifications_active_outlined,
    ),
    'STREAK_7' => (
      name: l10n.badgeStreak7,
      how: l10n.badgeStreak7How,
      icon: Icons.local_fire_department_outlined,
    ),
    'STREAK_30' => (
      name: l10n.badgeStreak30,
      how: l10n.badgeStreak30How,
      icon: Icons.local_fire_department,
    ),
    'STREAK_100' => (
      name: l10n.badgeStreak100,
      how: l10n.badgeStreak100How,
      icon: Icons.wb_sunny_outlined,
    ),
    'EXCELLENT_10' => (
      name: l10n.badgeExcellent10,
      how: l10n.badgeExcellent10How,
      icon: Icons.diamond_outlined,
    ),
    'EXCELLENT_50' => (
      name: l10n.badgeExcellent50,
      how: l10n.badgeExcellent50How,
      icon: Icons.auto_awesome,
    ),
    'GOALS_5' => (
      name: l10n.badgeGoals5,
      how: l10n.badgeGoals5How,
      icon: Icons.explore_outlined,
    ),
    'GOALS_20' => (
      name: l10n.badgeGoals20,
      how: l10n.badgeGoals20How,
      icon: Icons.track_changes,
    ),
    'GOALS_ON_TIME_5' => (
      name: l10n.badgeGoalsOnTime5,
      how: l10n.badgeGoalsOnTime5How,
      icon: Icons.hourglass_bottom,
    ),
    'JUZ_1' => (
      name: l10n.badgeJuz1,
      how: l10n.badgeJuz1How,
      icon: Icons.light_mode_outlined,
    ),
    'JUZ_5' => (
      name: l10n.badgeJuz5,
      how: l10n.badgeJuz5How,
      icon: Icons.eco_outlined,
    ),
    'JUZ_10' => (
      name: l10n.badgeJuz10,
      how: l10n.badgeJuz10How,
      icon: Icons.door_front_door_outlined,
    ),
    'JUZ_15' => (
      name: l10n.badgeJuz15,
      how: l10n.badgeJuz15How,
      icon: Icons.architecture,
    ),
    'JUZ_20' => (
      name: l10n.badgeJuz20,
      how: l10n.badgeJuz20How,
      icon: Icons.roofing,
    ),
    'JUZ_25' => (
      name: l10n.badgeJuz25,
      how: l10n.badgeJuz25How,
      icon: Icons.mosque_outlined,
    ),
    'JUZ_30' => (
      name: l10n.badgeJuz30,
      how: l10n.badgeJuz30How,
      icon: Icons.location_city,
    ),
    'PERFECT_WEEK' => (
      name: l10n.badgePerfectWeek,
      how: l10n.badgePerfectWeekHow,
      icon: Icons.event_available_outlined,
    ),
    'COMEBACK' => (
      name: l10n.badgeComeback,
      how: l10n.badgeComebackHow,
      icon: Icons.refresh,
    ),
    'ACTIVE_WEEKS_8' => (
      name: l10n.badgeActiveWeeks8,
      how: l10n.badgeActiveWeeks8How,
      icon: Icons.all_inclusive,
    ),
    _ => (name: l10n.badgeUnknown, how: '', icon: Icons.emoji_events_outlined),
  };
}

String encouragementText(AppLocalizations l10n, EncouragementCode code) {
  return switch (code) {
    EncouragementCode.mashallah => l10n.encouragementMashallah,
    EncouragementCode.proud => l10n.encouragementProud,
    EncouragementCode.keepGoing => l10n.encouragementKeepGoing,
    EncouragementCode.wellDone => l10n.encouragementWellDone,
    EncouragementCode.dua => l10n.encouragementDua,
  };
}

/// Keeps a name's own punctuation in place inside right-to-left text.
String isolateName(BuildContext context, String name) =>
    Directionality.of(context) == TextDirection.rtl
    ? '\u2068$name\u2069'
    : name;

/// "Dec 28" in the page's language; the raw text if it is not a date.
String shortDate(BuildContext context, String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.MMMd(locale).format(date.toLocal());
}
