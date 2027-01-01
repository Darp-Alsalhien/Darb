package com.darb.scoring;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

/** One COMPLETED goal, reduced to what scoring needs. */
public record GoalEntry(
        UUID studentId,
        LocalDate dueDate,
        LocalDate completedDate,
        Instant updatedAt) {
}
