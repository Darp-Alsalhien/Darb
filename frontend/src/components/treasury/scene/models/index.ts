import type { TreasureCode } from "../../codes";
import type { Kit } from "../kit";
import { astrolabe, compass, hourglass } from "./aim";
import { championCup, fountain, keptChest, summitFlag, sundial } from "./awards";
import { cutGem, starGem } from "./craft";
import { emberCage, lantern, smallSun } from "./flame";
import { risingRibbon, sevenPearls, wovenKnot } from "./heart";
import { bridge, dome, glowingCity, lightSeed, minaret, smallGate, sprout } from "./path";
import { crystalBell, echoSpiral, frozenWave } from "./voice";

export const MODELS: Record<TreasureCode, (kit: Kit) => void> = {
  FIRST_RECITATION: frozenWave,
  RECITATIONS_25: echoSpiral,
  RECITATIONS_100: crystalBell,
  STREAK_7: emberCage,
  STREAK_30: lantern,
  STREAK_100: smallSun,
  EXCELLENT_10: cutGem,
  EXCELLENT_50: starGem,
  GOALS_5: compass,
  GOALS_20: astrolabe,
  GOALS_ON_TIME_5: hourglass,
  JUZ_1: lightSeed,
  JUZ_5: sprout,
  JUZ_10: smallGate,
  JUZ_15: bridge,
  JUZ_20: dome,
  JUZ_25: minaret,
  JUZ_30: glowingCity,
  PERFECT_WEEK: sevenPearls,
  COMEBACK: risingRibbon,
  ACTIVE_WEEKS_8: wovenKnot,
  AWARD_MEMORIZATION: keptChest,
  AWARD_ATTENDANCE: sundial,
  AWARD_RECITATION: fountain,
  AWARD_COMPETITION: championCup,
  AWARD_MILESTONE: summitFlag,
};
