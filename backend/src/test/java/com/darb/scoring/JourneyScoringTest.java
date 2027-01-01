package com.darb.scoring;

import com.darb.entities.enums.AttendanceStatus;
import com.darb.entities.enums.RecitationGrade;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.stream.IntStream;

import static com.darb.entities.enums.AttendanceStatus.ABSENT;
import static com.darb.entities.enums.AttendanceStatus.EXCUSED;
import static com.darb.entities.enums.AttendanceStatus.HOLIDAY;
import static com.darb.entities.enums.AttendanceStatus.LATE;
import static com.darb.entities.enums.AttendanceStatus.PRESENT;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

class JourneyScoringTest {

    private static final ZoneId RIYADH = ZoneId.of("Asia/Riyadh");
    private static final LocalDate MONDAY = LocalDate.of(2026, 3, 2);
    private static final UUID STUDENT = UUID.randomUUID();
    private static final UUID CIRCLE = UUID.randomUUID();

    @Test
    void grades_scoreTenPlusTwicePerGradeStep() {
        assertEquals(20, JourneyScoring.recitationPoints(RecitationGrade.EXCELLENT));
        assertEquals(18, JourneyScoring.recitationPoints(RecitationGrade.VERY_GOOD));
        assertEquals(16, JourneyScoring.recitationPoints(RecitationGrade.GOOD));
        assertEquals(14, JourneyScoring.recitationPoints(RecitationGrade.ACCEPTABLE));
        assertEquals(12, JourneyScoring.recitationPoints(RecitationGrade.POOR));
    }

    @Test
    void recitations_onlyBestPerStudentPerCirclePerDayCounts() {
        List<RecitationEntry> recitations = List.of(
                staffRecitation(CIRCLE, MONDAY, RecitationGrade.POOR),
                staffRecitation(CIRCLE, MONDAY, RecitationGrade.EXCELLENT),
                staffRecitation(CIRCLE, MONDAY, RecitationGrade.GOOD),
                staffRecitation(UUID.randomUUID(), MONDAY, RecitationGrade.POOR),
                staffRecitation(CIRCLE, MONDAY.plusDays(1), RecitationGrade.GOOD));

        assertEquals(20 + 12 + 16, total(List.of(), recitations));
    }

    @Test
    void selfReport_scoresZeroUntilVerified() {
        RecitationEntry unverified = new RecitationEntry(
                STUDENT, CIRCLE, MONDAY, RecitationGrade.EXCELLENT, true, null);
        RecitationEntry verified = new RecitationEntry(
                STUDENT, CIRCLE, MONDAY, RecitationGrade.GOOD, true, Instant.now());

        assertEquals(0, total(List.of(), List.of(unverified)));
        // An unverified EXCELLENT must not displace a verified GOOD on the same day.
        assertEquals(16, total(List.of(), List.of(unverified, verified)));
    }

    @Test
    void ungradedRecitation_neverScoresOrDisplacesAGradedOne() {
        RecitationEntry selfReport = new RecitationEntry(STUDENT, CIRCLE, MONDAY, null, true, null);
        RecitationEntry ungraded = new RecitationEntry(STUDENT, CIRCLE, MONDAY, null, false, null);

        assertFalse(selfReport.counts());
        assertFalse(ungraded.counts());
        assertEquals(0, total(List.of(), List.of(selfReport, ungraded)));
        assertEquals(16, total(List.of(), List.of(
                selfReport, staffRecitation(CIRCLE, MONDAY, RecitationGrade.GOOD), ungraded)));
    }

    @Test
    void attendance_presentTenLateSixOthersZero() {
        assertEquals(10, JourneyScoring.attendancePoints(PRESENT));
        assertEquals(6, JourneyScoring.attendancePoints(LATE));
        assertEquals(0, JourneyScoring.attendancePoints(ABSENT));
        assertEquals(0, JourneyScoring.attendancePoints(EXCUSED));
        assertEquals(0, JourneyScoring.attendancePoints(HOLIDAY));
    }

    @Test
    void streak_lateContinuesTheStreak() {
        assertStreak(3, 3, attendance(0, PRESENT), attendance(1, LATE), attendance(2, PRESENT));
    }

    @Test
    void streak_staffExcuseIsNeutralButSelfSubmittedExcuseResets() {
        assertStreak(2, 2, attendance(0, PRESENT), attendance(1, EXCUSED), attendance(2, PRESENT));
        assertStreak(1, 1,
                attendance(0, PRESENT),
                new AttendanceEntry(UUID.randomUUID(), STUDENT, MONDAY.plusDays(1), LocalTime.NOON, EXCUSED, true),
                attendance(2, PRESENT));
    }

    @Test
    void streak_holidayIsNeutralAndAbsenceResets() {
        assertStreak(2, 2, attendance(0, PRESENT), attendance(1, HOLIDAY), attendance(2, PRESENT));
        assertStreak(1, 2,
                attendance(3, PRESENT), attendance(0, PRESENT), attendance(2, ABSENT), attendance(1, PRESENT));
    }

    @Test
    void streak_sameDayIsOrderedByScheduledStart() {
        AttendanceEntry evening = new AttendanceEntry(
                new UUID(0, 1), STUDENT, MONDAY, LocalTime.of(18, 0), PRESENT, false);
        AttendanceEntry morning = new AttendanceEntry(
                new UUID(0, 2), STUDENT, MONDAY, LocalTime.of(8, 0), ABSENT, false);

        assertEquals(1, JourneyScoring.streak(List.of(evening, morning)).current());
    }

    @Test
    void ties_shareARankAndTheNextRankIsSkipped() {
        UUID a = UUID.randomUUID();
        UUID b = UUID.randomUUID();
        UUID c = UUID.randomUUID();
        List<JourneyScoring.Rank> ranks = JourneyScoring.rank(List.of(c, a, b), List.of(
                new JourneyScoring.Award(a, MONDAY, 20),
                new JourneyScoring.Award(b, MONDAY, 20),
                new JourneyScoring.Award(c, MONDAY, 10)));

        assertEquals(List.of(
                new JourneyScoring.Rank(1, a, 20),
                new JourneyScoring.Rank(1, b, 20),
                new JourneyScoring.Rank(3, c, 10)), ranks);
    }

    @Test
    void zeroPointStudent_isNotRanked() {
        UUID scored = UUID.randomUUID();
        UUID absent = UUID.randomUUID();
        UUID idle = UUID.randomUUID();
        List<JourneyScoring.Rank> ranks = JourneyScoring.rank(List.of(absent, idle, scored), List.of(
                new JourneyScoring.Award(scored, MONDAY, 10),
                new JourneyScoring.Award(absent, MONDAY, 0)));

        assertEquals(List.of(new JourneyScoring.Rank(1, scored, 10)), ranks);
    }

    @Test
    void weekBoundary_followsTheMosqueTimezone() {
        // Sunday 22:00 UTC is already Monday in Riyadh, still Sunday in New York.
        Instant instant = Instant.parse("2026-03-08T22:00:00Z");
        LocalDate riyadh = LocalDate.ofInstant(instant, JourneyScoring.zone("Asia/Riyadh"));
        LocalDate newYork = LocalDate.ofInstant(instant, JourneyScoring.zone("America/New_York"));

        assertEquals(LocalDate.of(2026, 3, 9), JourneyScoring.weekStart(riyadh));
        assertEquals(MONDAY, JourneyScoring.weekStart(newYork));

        GoalEntry undated = new GoalEntry(STUDENT, null, null, instant);
        List<JourneyScoring.Award> awards = JourneyScoring.awards(
                List.of(), List.of(), List.of(undated), ZoneId.of("America/New_York"));
        assertEquals(20, JourneyScoring.weekTotal(awards, MONDAY));
        assertEquals(0, JourneyScoring.weekTotal(awards, MONDAY.plusWeeks(1)));
    }

    @Test
    void weekTotal_includesMondayAndSundayOnly() {
        List<JourneyScoring.Award> awards = List.of(
                new JourneyScoring.Award(STUDENT, MONDAY.minusDays(1), 1),
                new JourneyScoring.Award(STUDENT, MONDAY, 2),
                new JourneyScoring.Award(STUDENT, MONDAY.plusDays(6), 4),
                new JourneyScoring.Award(STUDENT, MONDAY.plusDays(7), 8));

        assertEquals(6, JourneyScoring.weekTotal(awards, MONDAY));
    }

    @Test
    void timezone_nullOrUnknownFallsBackToRiyadh() {
        assertEquals(RIYADH, JourneyScoring.zone(null));
        assertEquals(RIYADH, JourneyScoring.zone("Not/AZone"));
    }

    @Test
    void goals_nullDueOrCompletedDateScoresTwenty() {
        Instant now = Instant.now();
        assertEquals(30, JourneyScoring.goalPoints(new GoalEntry(STUDENT, MONDAY, MONDAY, now)));
        assertEquals(20, JourneyScoring.goalPoints(new GoalEntry(STUDENT, MONDAY, MONDAY.plusDays(1), now)));
        assertEquals(20, JourneyScoring.goalPoints(new GoalEntry(STUDENT, null, MONDAY, now)));
        assertEquals(20, JourneyScoring.goalPoints(new GoalEntry(STUDENT, MONDAY, null, now)));
    }

    @Test
    void level_needsOneHundredTimesLevelNumberToFinish() {
        assertEquals(new JourneyScoring.Level(1, 0, 100), JourneyScoring.level(0));
        assertEquals(new JourneyScoring.Level(1, 99, 100), JourneyScoring.level(99));
        assertEquals(new JourneyScoring.Level(2, 0, 200), JourneyScoring.level(100));
        assertEquals(new JourneyScoring.Level(3, 0, 300), JourneyScoring.level(300));
        assertEquals(new JourneyScoring.Level(3, 299, 300), JourneyScoring.level(599));
        assertEquals(new JourneyScoring.Level(4, 0, 400), JourneyScoring.level(600));
    }

    @Test
    void displayName_isFirstNamePlusLastInitial() {
        assertEquals("Ahmad K.", JourneyScoring.displayName("Ahmad bin Yusuf Khan"));
        assertEquals("أحمد ع.", JourneyScoring.displayName("أحمد علي"));
        assertEquals("Ahmad", JourneyScoring.displayName("  Ahmad "));
    }

    @Test
    void displayName_arabicArticleIsSkippedForTheInitial() {
        assertEquals("عبدالرحمن ق.", JourneyScoring.displayName("عبدالرحمن بن يوسف القحطاني"));
    }

    @Test
    void displayName_arabicWithoutArticleIsUnchanged() {
        assertEquals("يوسف ح.", JourneyScoring.displayName("يوسف حسن"));
    }

    @Test
    void displayName_latinHyphenatedArticleIsSkipped() {
        assertEquals("Omar F.", JourneyScoring.displayName("Omar Al-Faruqi"));
        assertEquals("Omar F.", JourneyScoring.displayName("Omar al-Faruqi"));
        assertEquals("Omar M.", JourneyScoring.displayName("Omar El-Masry"));
        assertEquals("Omar M.", JourneyScoring.displayName("Omar el-Masry"));
        assertEquals("Omar A.", JourneyScoring.displayName("Omar Ali"));
    }

    @Test
    void displayName_oneWordNameIsShownWhole() {
        assertEquals("القحطاني", JourneyScoring.displayName("القحطاني"));
    }

    @Test
    void displayName_lastPartThatIsOnlyTheArticleIsKept() {
        assertEquals("يوسف ا.", JourneyScoring.displayName("يوسف ال"));
        assertEquals("Omar A.", JourneyScoring.displayName("Omar Al-"));
    }

    @Test
    void badges_areListedByFamily() {
        assertEquals(List.of(
                        "FIRST_RECITATION", "RECITATIONS_25", "RECITATIONS_100",
                        "STREAK_7", "STREAK_30", "STREAK_100",
                        "EXCELLENT_10", "EXCELLENT_50",
                        "GOALS_5", "GOALS_20", "GOALS_ON_TIME_5",
                        "JUZ_1", "JUZ_5", "JUZ_10", "JUZ_15", "JUZ_20", "JUZ_25", "JUZ_30",
                        "PERFECT_WEEK", "COMEBACK", "ACTIVE_WEEKS_8"),
                badges(List.of(), List.of(), List.of(), 0).stream().map(JourneyScoring.Badge::code).toList());
    }

    @Test
    void badge_recitations100_nearMissAndEarned() {
        assertBadge("RECITATIONS_100", false, 99, badges(List.of(), recitations(99, RecitationGrade.GOOD), List.of(), 0));
        assertBadge("RECITATIONS_100", true, 100, badges(List.of(), recitations(100, RecitationGrade.GOOD), List.of(), 0));
    }

    @Test
    void badge_streak100_usesTheLongestStreak() {
        assertBadge("STREAK_100", false, 99, badges(presentRun(99), List.of(), List.of(), 0));
        List<AttendanceEntry> broken = new ArrayList<>(presentRun(100));
        broken.add(attendance(100, ABSENT));
        assertBadge("STREAK_100", true, 100, badges(broken, List.of(), List.of(), 0));
    }

    @Test
    void badge_excellent50_countsOnlyExcellent() {
        List<RecitationEntry> nearly = new ArrayList<>(recitations(49, RecitationGrade.EXCELLENT));
        nearly.add(staffRecitation(CIRCLE, MONDAY, RecitationGrade.VERY_GOOD));
        assertBadge("EXCELLENT_50", false, 49, badges(List.of(), nearly, List.of(), 0));
        assertBadge("EXCELLENT_50", true, 50,
                badges(List.of(), recitations(50, RecitationGrade.EXCELLENT), List.of(), 0));
    }

    @Test
    void badge_goals20_nearMissAndEarned() {
        assertBadge("GOALS_20", false, 19, badges(List.of(), List.of(), goals(19, MONDAY, MONDAY), 0));
        assertBadge("GOALS_20", true, 20, badges(List.of(), List.of(), goals(20, MONDAY, MONDAY), 0));
    }

    @Test
    void badge_goalsOnTime_ignoresLateAndUndatedGoals() {
        List<GoalEntry> nearly = new ArrayList<>(goals(4, MONDAY, MONDAY));
        nearly.addAll(goals(1, MONDAY, MONDAY.plusDays(1)));
        nearly.addAll(goals(1, null, MONDAY));
        nearly.addAll(goals(1, MONDAY, null));
        assertBadge("GOALS_ON_TIME_5", false, 4, badges(List.of(), List.of(), nearly, 0));
        assertBadge("GOALS_ON_TIME_5", true, 5, badges(List.of(), List.of(), goals(5, MONDAY, MONDAY), 0));
    }

    @Test
    void badge_juzSteps_nearMissAndEarned() {
        for (int target : new int[] {5, 15, 20, 25}) {
            assertBadge("JUZ_" + target, false, target - 1, badges(List.of(), List.of(), List.of(), target - 1));
            assertBadge("JUZ_" + target, true, target, badges(List.of(), List.of(), List.of(), target));
        }
    }

    @Test
    void badge_perfectWeek_needsTwoSessionsAllPresentInAFinishedWeek() {
        assertPerfectWeek(true, attendance(0, PRESENT), attendance(2, PRESENT), attendance(4, HOLIDAY));
        assertPerfectWeek(false, attendance(0, PRESENT), attendance(2, HOLIDAY));
        assertPerfectWeek(false, attendance(0, PRESENT), attendance(2, PRESENT), attendance(4, LATE));
        assertPerfectWeek(false, attendance(0, PRESENT), attendance(2, PRESENT), attendance(4, EXCUSED));
        // One session in each of two weeks, and two sessions in the week still running.
        assertPerfectWeek(false, attendance(0, PRESENT), attendance(7, PRESENT));
        assertPerfectWeek(false, attendance(14, PRESENT), attendance(15, PRESENT));
    }

    @Test
    void badge_comeback_needsThreeAttendedInARowAfterAnAbsence() {
        assertComeback(true, attendance(0, ABSENT), attendance(1, PRESENT), attendance(2, LATE),
                attendance(3, PRESENT));
        assertComeback(true, attendance(0, ABSENT), attendance(1, PRESENT), attendance(2, EXCUSED),
                attendance(3, PRESENT), attendance(4, HOLIDAY), attendance(5, PRESENT));
        assertComeback(false, attendance(0, ABSENT), attendance(1, PRESENT), attendance(2, PRESENT));
        // Attended before the absence does not count, and nor does a run with no absence at all.
        assertComeback(false, attendance(0, PRESENT), attendance(1, PRESENT), attendance(2, PRESENT),
                attendance(3, ABSENT));
        assertComeback(false, attendance(0, PRESENT), attendance(1, PRESENT), attendance(2, PRESENT));
        assertComeback(false, attendance(0, ABSENT), attendance(1, PRESENT), attendance(2, PRESENT),
                new AttendanceEntry(UUID.randomUUID(), STUDENT, MONDAY.plusDays(3), LocalTime.NOON, EXCUSED, true),
                attendance(4, PRESENT));
    }

    @Test
    void badge_activeWeeks8_countsDistinctWeeksWithPoints() {
        List<JourneyScoring.Award> seven = new ArrayList<>();
        for (int week = 0; week < 7; week++) {
            seven.add(new JourneyScoring.Award(STUDENT, MONDAY.plusWeeks(week), 10));
            seven.add(new JourneyScoring.Award(STUDENT, MONDAY.plusWeeks(week).plusDays(6), 10));
        }
        seven.add(new JourneyScoring.Award(STUDENT, MONDAY.plusWeeks(7), 0));
        assertBadge("ACTIVE_WEEKS_8", false, 7,
                JourneyScoring.badges(List.of(), List.of(), List.of(), seven, MONDAY, 0));

        seven.add(new JourneyScoring.Award(STUDENT, MONDAY.plusWeeks(9), 6));
        assertBadge("ACTIVE_WEEKS_8", true, 8,
                JourneyScoring.badges(List.of(), List.of(), List.of(), seven, MONDAY, 0));
    }

    /** The running week is the third one after MONDAY. */
    private static List<JourneyScoring.Badge> badges(List<AttendanceEntry> attendance,
            List<RecitationEntry> recitations, List<GoalEntry> goals, int juz) {
        return JourneyScoring.badges(attendance, recitations, goals, List.of(), MONDAY.plusWeeks(2), juz);
    }

    private static void assertBadge(String code, boolean earned, int progress, List<JourneyScoring.Badge> badges) {
        JourneyScoring.Badge badge = badges.stream().filter(b -> b.code().equals(code)).findFirst().orElseThrow();
        assertEquals(earned, badge.earned(), code);
        assertEquals(progress, badge.progress(), code);
    }

    private static void assertPerfectWeek(boolean earned, AttendanceEntry... entries) {
        assertBadge("PERFECT_WEEK", earned, earned ? 1 : 0, badges(List.of(entries), List.of(), List.of(), 0));
    }

    private static void assertComeback(boolean earned, AttendanceEntry... entries) {
        assertBadge("COMEBACK", earned, earned ? 1 : 0, badges(List.of(entries), List.of(), List.of(), 0));
    }

    private static List<AttendanceEntry> presentRun(int length) {
        return IntStream.range(0, length).mapToObj(day -> attendance(day, PRESENT)).toList();
    }

    private static List<RecitationEntry> recitations(int count, RecitationGrade grade) {
        return Collections.nCopies(count, staffRecitation(CIRCLE, MONDAY, grade));
    }

    private static List<GoalEntry> goals(int count, LocalDate due, LocalDate completed) {
        return Collections.nCopies(count, new GoalEntry(STUDENT, due, completed, Instant.EPOCH));
    }

    private static RecitationEntry staffRecitation(UUID circleId, LocalDate date, RecitationGrade grade) {
        return new RecitationEntry(STUDENT, circleId, date, grade, false, null);
    }

    private static AttendanceEntry attendance(int day, AttendanceStatus status) {
        return new AttendanceEntry(
                UUID.randomUUID(), STUDENT, MONDAY.plusDays(day), LocalTime.NOON, status, false);
    }

    private static void assertStreak(int current, int longest, AttendanceEntry... entries) {
        assertEquals(new JourneyScoring.Streak(current, longest), JourneyScoring.streak(List.of(entries)));
    }

    private static int total(List<AttendanceEntry> attendance, List<RecitationEntry> recitations) {
        return JourneyScoring.total(JourneyScoring.awards(attendance, recitations, List.of(), RIYADH));
    }
}
