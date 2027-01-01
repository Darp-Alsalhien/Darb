import '../model.dart';
import 'aim.dart';
import 'awards.dart';
import 'craft.dart';
import 'flame.dart';
import 'heart.dart';
import 'path.dart';
import 'voice.dart';

const Map<String, void Function(TreasureModel)> _builders = {
  'FIRST_RECITATION': frozenWave,
  'RECITATIONS_25': echoSpiral,
  'RECITATIONS_100': crystalBell,
  'STREAK_7': emberCage,
  'STREAK_30': lantern,
  'STREAK_100': smallSun,
  'EXCELLENT_10': cutGem,
  'EXCELLENT_50': starGem,
  'GOALS_5': compass,
  'GOALS_20': astrolabe,
  'GOALS_ON_TIME_5': hourglass,
  'JUZ_1': lightSeed,
  'JUZ_5': sprout,
  'JUZ_10': smallGate,
  'JUZ_15': bridge,
  'JUZ_20': dome,
  'JUZ_25': minaret,
  'JUZ_30': glowingCity,
  'PERFECT_WEEK': sevenPearls,
  'COMEBACK': risingRibbon,
  'ACTIVE_WEEKS_8': wovenKnot,
  'AWARD_MEMORIZATION': keptChest,
  'AWARD_ATTENDANCE': sundial,
  'AWARD_RECITATION': fountain,
  'AWARD_COMPETITION': championCup,
  'AWARD_MILESTONE': summitFlag,
};

final _cache = <String, TreasureModel>{};

/// The model for [code]; a plain keepsake box for a code this app does not
/// know. Built once and reused.
TreasureModel modelFor(String code) {
  final build = _builders[code];
  return _cache.putIfAbsent(build == null ? '' : code, () {
    final model = TreasureModel();
    (build ?? keepsake)(model);
    return model;
  });
}
