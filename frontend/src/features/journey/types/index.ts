import type { PathWorld } from "@/components/living-path/index.ts";
import type { Instant, LocalDate, Uuid } from "@/lib/types/api.ts";

export type BadgeCode =
  | "FIRST_RECITATION"
  | "RECITATIONS_25"
  | "RECITATIONS_100"
  | "STREAK_7"
  | "STREAK_30"
  | "STREAK_100"
  | "EXCELLENT_10"
  | "EXCELLENT_50"
  | "GOALS_5"
  | "GOALS_20"
  | "GOALS_ON_TIME_5"
  | "JUZ_1"
  | "JUZ_5"
  | "JUZ_10"
  | "JUZ_15"
  | "JUZ_20"
  | "JUZ_25"
  | "JUZ_30"
  | "PERFECT_WEEK"
  | "COMEBACK"
  | "ACTIVE_WEEKS_8";

export interface JourneyBadge {
  code: BadgeCode;
  earned: boolean;
  progress: number;
  target: number;
}

export interface JourneyWeek {
  start: LocalDate;
  end: LocalDate;
  points: number;
  sessionsAttended: number;
  sessionsScheduled: number;
  recitations: number;
}

export interface JourneyHistoryPoint {
  weekStart: LocalDate;
  points: number;
}

export interface Journey {
  /** Missing means VALLEY. */
  pathWorld?: PathWorld;
  studentId: Uuid;
  fullName: string;
  memorizedJuz: number;
  totalJuz: number;
  totalPoints: number;
  level: { number: number; pointsInLevel: number; pointsForNext: number };
  currentStreak: number;
  longestStreak: number;
  week: JourneyWeek;
  history: JourneyHistoryPoint[];
  badges: JourneyBadge[];
  nextGoal: { id: Uuid; title: string; dueDate?: LocalDate | null } | null;
  circles: { id: Uuid; name: string }[];
}

export interface LeaderboardEntry {
  rank: number;
  displayName: string;
  points: number;
  isMe: boolean;
}

export interface LeaderboardChallenge {
  targetPoints: number;
  currentPoints: number;
  completed: boolean;
}

export interface Leaderboard {
  circleId: Uuid;
  weekStart: LocalDate;
  weekEnd: LocalDate;
  participants: number;
  top: LeaderboardEntry[];
  me: { rank: number; points: number } | null;
  challenge: LeaderboardChallenge;
  /** Staff only. */
  all?: {
    rank: number;
    studentId: Uuid;
    fullName: string;
    displayName: string;
    points: number;
  }[];
}

export type EncouragementCode =
  | "MASHALLAH"
  | "PROUD"
  | "KEEP_GOING"
  | "WELL_DONE"
  | "DUA";

export interface Encouragement {
  id: Uuid;
  studentId: Uuid;
  code: EncouragementCode;
  parentName: string;
  createdAt: Instant;
}
