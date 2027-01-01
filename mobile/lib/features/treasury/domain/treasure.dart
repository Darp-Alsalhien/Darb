/// The treasures: 21 badges from the journey and 5 teacher awards. Look them
/// up by code, never by position.
library;

enum TreasureFamily { voice, flame, craft, aim, path, heart, award, other }

const kBadgeCodes = [
  'FIRST_RECITATION',
  'RECITATIONS_25',
  'RECITATIONS_100',
  'STREAK_7',
  'STREAK_30',
  'STREAK_100',
  'EXCELLENT_10',
  'EXCELLENT_50',
  'GOALS_5',
  'GOALS_20',
  'GOALS_ON_TIME_5',
  'JUZ_1',
  'JUZ_5',
  'JUZ_10',
  'JUZ_15',
  'JUZ_20',
  'JUZ_25',
  'JUZ_30',
  'PERFECT_WEEK',
  'COMEBACK',
  'ACTIVE_WEEKS_8',
];

const kAwardCodes = [
  'AWARD_MEMORIZATION',
  'AWARD_ATTENDANCE',
  'AWARD_RECITATION',
  'AWARD_COMPETITION',
  'AWARD_MILESTONE',
];

const kTreasureCodes = [...kBadgeCodes, ...kAwardCodes];

/// Codes the app does not know are [TreasureFamily.other].
TreasureFamily familyOf(String code) {
  if (!kTreasureCodes.contains(code)) return TreasureFamily.other;
  if (code.startsWith('AWARD')) return TreasureFamily.award;
  if (code.startsWith('JUZ')) return TreasureFamily.path;
  if (code.contains('RECITATION')) return TreasureFamily.voice;
  if (code.startsWith('STREAK')) return TreasureFamily.flame;
  if (code.startsWith('EXCELLENT')) return TreasureFamily.craft;
  if (code.startsWith('GOALS')) return TreasureFamily.aim;
  return TreasureFamily.heart;
}
