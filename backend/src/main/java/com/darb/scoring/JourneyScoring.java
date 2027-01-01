package com.darb.scoring;

import com.darb.entities.enums.AttendanceStatus;
import com.darb.entities.enums.RecitationGrade;

import java.time.DateTimeException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

/** Points, levels, streaks and ranking. Everything is derived on read; nothing is stored. */
public final class JourneyScoring {

    public static final int CHALLENGE_POINTS_PER_STUDENT = 40;

    private static final ZoneId DEFAULT_ZONE = ZoneId.of("Asia/Riyadh");

    /** Points earned by a student on a date. */
    public record Award(UUID studentId, LocalDate date, int points) {
    }

    public record Level(int number, int pointsInLevel, int pointsForNext) {
    }

    public record Streak(int current, int longest) {
    }

    public record Rank(int rank, UUID studentId, int points) {
    }

    public record Badge(String code, boolean earned, int progress, int target) {
    }

    private JourneyScoring() {
    }

    public static ZoneId zone(String timezone) {
        if (timezone == null || timezone.isBlank()) {
            return DEFAULT_ZONE;
        }
        try {
            return ZoneId.of(timezone);
        } catch (DateTimeException e) {
            return DEFAULT_ZONE;
        }
    }

    /** The Monday of the week containing the date. */
    public static LocalDate weekStart(LocalDate date) {
        return date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }

    public static int attendancePoints(AttendanceStatus status) {
        return switch (status) {
            case PRESENT -> 10;
            case LATE -> 6;
            case ABSENT, EXCUSED, HOLIDAY -> 0;
        };
    }

    public static int recitationPoints(RecitationGrade grade) {
        return 10 + 2 * grade.getNumericValue();
    }

    public static int goalPoints(GoalEntry goal) {
        return onTime(goal) ? 30 : 20;
    }

    private static boolean onTime(GoalEntry goal) {
        return goal.completedDate() != null
                && goal.dueDate() != null
                && !goal.completedDate().isAfter(goal.dueDate());
    }

    public static List<Award> awards(
            List<AttendanceEntry> attendance,
            List<RecitationEntry> recitations,
            List<GoalEntry> goals,
            ZoneId zone) {
        List<Award> awards = new ArrayList<>();
        for (AttendanceEntry a : attendance) {
            awards.add(new Award(a.studentId(), a.sessionDate(), attendancePoints(a.status())));
        }

        // Only the best recitation per student per circle per day counts.
        record Day(UUID studentId, UUID circleId, LocalDate date) {
        }
        Map<Day, Integer> best = new HashMap<>();
        for (RecitationEntry r : recitations) {
            if (r.counts()) {
                best.merge(new Day(r.studentId(), r.circleId(), r.sessionDate()),
                        recitationPoints(r.grade()), Math::max);
            }
        }
        best.forEach((day, points) -> awards.add(new Award(day.studentId(), day.date(), points)));

        for (GoalEntry g : goals) {
            LocalDate date = g.completedDate() != null
                    ? g.completedDate()
                    : LocalDate.ofInstant(g.updatedAt(), zone);
            awards.add(new Award(g.studentId(), date, goalPoints(g)));
        }
        return awards;
    }

    public static int total(List<Award> awards) {
        return awards.stream().mapToInt(Award::points).sum();
    }

    /** Points earned in the Monday..Sunday week starting on the given Monday. */
    public static int weekTotal(List<Award> awards, LocalDate monday) {
        return awards.stream()
                .filter(a -> weekStart(a.date()).equals(monday))
                .mapToInt(Award::points)
                .sum();
    }

    /** Level n needs 100 * n points to finish. */
    public static Level level(int totalPoints) {
        int number = 1;
        int remaining = totalPoints;
        while (remaining >= 100 * number) {
            remaining -= 100 * number;
            number++;
        }
        return new Level(number, remaining, 100 * number);
    }

    /**
     * Consecutive PRESENT/LATE sessions. HOLIDAY and staff-confirmed EXCUSED are neutral;
     * ABSENT and a self-submitted excuse reset.
     */
    public static Streak streak(List<AttendanceEntry> attendance) {
        List<AttendanceEntry> ordered = inSessionOrder(attendance);
        int current = 0;
        int longest = 0;
        for (AttendanceEntry a : ordered) {
            switch (a.status()) {
                case PRESENT, LATE -> longest = Math.max(longest, ++current);
                case ABSENT -> current = 0;
                case EXCUSED -> current = a.excuseSelfSubmitted() ? 0 : current;
                case HOLIDAY -> {
                }
            }
        }
        return new Streak(current, longest);
    }

    private static List<AttendanceEntry> inSessionOrder(List<AttendanceEntry> attendance) {
        return attendance.stream()
                .sorted(Comparator.comparing(AttendanceEntry::sessionDate)
                        .thenComparing(AttendanceEntry::scheduledStart)
                        .thenComparing(AttendanceEntry::id))
                .toList();
    }

    /**
     * Every badge, grouped by family. {@code recitations} are the counting ones, {@code goals} the
     * completed ones, and {@code currentMonday} starts the week that is still running.
     */
    public static List<Badge> badges(
            List<AttendanceEntry> attendance,
            List<RecitationEntry> recitations,
            List<GoalEntry> goals,
            List<Award> awards,
            LocalDate currentMonday,
            int memorizedJuz) {
        int recited = recitations.size();
        int longestStreak = streak(attendance).longest();
        int excellent = (int) recitations.stream()
                .filter(r -> r.grade() == RecitationGrade.EXCELLENT)
                .count();
        int completed = goals.size();
        int completedOnTime = (int) goals.stream().filter(JourneyScoring::onTime).count();
        int activeWeeks = (int) awards.stream()
                .filter(a -> a.points() > 0)
                .map(a -> weekStart(a.date()))
                .distinct()
                .count();

        return List.of(
                badge("FIRST_RECITATION", recited, 1),
                badge("RECITATIONS_25", recited, 25),
                badge("RECITATIONS_100", recited, 100),
                badge("STREAK_7", longestStreak, 7),
                badge("STREAK_30", longestStreak, 30),
                badge("STREAK_100", longestStreak, 100),
                badge("EXCELLENT_10", excellent, 10),
                badge("EXCELLENT_50", excellent, 50),
                badge("GOALS_5", completed, 5),
                badge("GOALS_20", completed, 20),
                badge("GOALS_ON_TIME_5", completedOnTime, 5),
                badge("JUZ_1", memorizedJuz, 1),
                badge("JUZ_5", memorizedJuz, 5),
                badge("JUZ_10", memorizedJuz, 10),
                badge("JUZ_15", memorizedJuz, 15),
                badge("JUZ_20", memorizedJuz, 20),
                badge("JUZ_25", memorizedJuz, 25),
                badge("JUZ_30", memorizedJuz, 30),
                badge("PERFECT_WEEK", hasPerfectWeek(attendance, currentMonday) ? 1 : 0, 1),
                badge("COMEBACK", hasComeback(attendance) ? 1 : 0, 1),
                badge("ACTIVE_WEEKS_8", activeWeeks, 8));
    }

    private static Badge badge(String code, int value, int target) {
        return new Badge(code, value >= target, Math.min(value, target), target);
    }

    /** A finished week with at least two non-holiday sessions, every one of them PRESENT. */
    private static boolean hasPerfectWeek(List<AttendanceEntry> attendance, LocalDate currentMonday) {
        return attendance.stream()
                .filter(a -> a.status() != AttendanceStatus.HOLIDAY && a.sessionDate().isBefore(currentMonday))
                .collect(Collectors.groupingBy(a -> weekStart(a.sessionDate())))
                .values().stream()
                .anyMatch(week -> week.size() >= 2
                        && week.stream().allMatch(a -> a.status() == AttendanceStatus.PRESENT));
    }

    /** Three attended sessions in a row at some point after an ABSENT. */
    private static boolean hasComeback(List<AttendanceEntry> attendance) {
        boolean absentBefore = false;
        int run = 0;
        for (AttendanceEntry a : inSessionOrder(attendance)) {
            switch (a.status()) {
                case PRESENT, LATE -> {
                    if (absentBefore && ++run >= 3) {
                        return true;
                    }
                }
                case ABSENT -> {
                    absentBefore = true;
                    run = 0;
                }
                case EXCUSED -> run = a.excuseSelfSubmitted() ? 0 : run;
                case HOLIDAY -> {
                }
            }
        }
        return false;
    }

    /**
     * Competition ranking (1, 1, 3). Students with zero points are left out.
     * Tied students keep the order of the supplied list.
     */
    public static List<Rank> rank(List<UUID> studentIds, List<Award> awards) {
        Map<UUID, Integer> totals = new HashMap<>();
        awards.forEach(a -> totals.merge(a.studentId(), a.points(), Integer::sum));

        List<UUID> scored = studentIds.stream()
                .filter(id -> totals.getOrDefault(id, 0) > 0)
                .sorted(Comparator.comparing((UUID id) -> totals.get(id)).reversed())
                .toList();

        List<Rank> ranks = new ArrayList<>(scored.size());
        for (int i = 0; i < scored.size(); i++) {
            int points = totals.get(scored.get(i));
            int rank = i > 0 && ranks.get(i - 1).points() == points ? ranks.get(i - 1).rank() : i + 1;
            ranks.add(new Rank(rank, scored.get(i), points));
        }
        return ranks;
    }

    /** First name plus the initial of the last name, skipping a leading article. */
    public static String displayName(String fullName) {
        String[] parts = fullName.strip().split("\\s+");
        if (parts.length == 1) {
            return parts[0];
        }
        String last = withoutArticle(parts[parts.length - 1]);
        return parts[0] + " " + last.substring(0, last.offsetByCodePoints(0, 1)) + ".";
    }

    private static String withoutArticle(String name) {
        if (name.startsWith("ال") && name.length() >= 4) {
            return name.substring(2);
        }
        if (name.length() > 3 && (name.regionMatches(true, 0, "Al-", 0, 3) || name.regionMatches(true, 0, "El-", 0, 3))) {
            return name.substring(3);
        }
        return name;
    }
}
