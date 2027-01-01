package com.darb.dtos.journey;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** Weekly circle ranking. Only staff receive {@code all}, the sole list carrying ids and full names. */
public record LeaderboardResponse(
        UUID circleId,
        LocalDate weekStart,
        LocalDate weekEnd,
        int participants,
        List<Entry> top,
        Me me,
        Challenge challenge,
        @JsonInclude(JsonInclude.Include.NON_NULL) List<StaffEntry> all) {

    public record Entry(int rank, String displayName, int points, boolean isMe) {
    }

    public record Me(int rank, int points) {
    }

    public record Challenge(int targetPoints, int currentPoints, boolean completed) {
    }

    public record StaffEntry(int rank, UUID studentId, String fullName, String displayName, int points) {
    }
}
