package com.darb.scoring;

import com.darb.entities.enums.AttendanceStatus;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

/** One recorded attendance row, reduced to what scoring needs. */
public record AttendanceEntry(
        UUID id,
        UUID studentId,
        LocalDate sessionDate,
        LocalTime scheduledStart,
        AttendanceStatus status,
        boolean excuseSelfSubmitted) {
}
