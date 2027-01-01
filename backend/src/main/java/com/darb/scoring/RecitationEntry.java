package com.darb.scoring;

import com.darb.entities.enums.RecitationGrade;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

/** One memorization record, reduced to what scoring needs. */
public record RecitationEntry(
        UUID studentId,
        UUID circleId,
        LocalDate sessionDate,
        RecitationGrade grade,
        boolean selfReported,
        Instant verifiedAt) {

    /** An ungraded record counts for nothing; a self-report also needs a staff grade. */
    public boolean counts() {
        return grade != null && (!selfReported || verifiedAt != null);
    }
}
