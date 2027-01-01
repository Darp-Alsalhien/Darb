package com.darb.dtos.journey;

import com.darb.entities.enums.PathWorld;
import com.darb.scoring.JourneyScoring;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** A student's progress along the 30-juz path. */
public record JourneyResponse(
        UUID studentId,
        String fullName,
        int memorizedJuz,
        int totalJuz,
        int totalPoints,
        JourneyScoring.Level level,
        int currentStreak,
        int longestStreak,
        Week week,
        List<HistoryPoint> history,
        List<JourneyScoring.Badge> badges,
        NextGoal nextGoal,
        List<CircleRef> circles,
        PathWorld pathWorld) {

    public record Week(
            LocalDate start,
            LocalDate end,
            int points,
            int sessionsAttended,
            int sessionsScheduled,
            int recitations) {
    }

    public record HistoryPoint(LocalDate weekStart, int points) {
    }

    public record NextGoal(UUID id, String title, LocalDate dueDate) {
    }

    public record CircleRef(UUID id, String name) {
    }
}
