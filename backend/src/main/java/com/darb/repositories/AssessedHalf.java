package com.darb.repositories;

import com.darb.entities.enums.PageHalf;

import java.time.LocalDate;
import java.util.UUID;

/** Minimal projection of a memorization attempt: which half-page was assessed, by whom, and when. */
public record AssessedHalf(UUID studentId, Short page, PageHalf half, LocalDate sessionDate) {
}
