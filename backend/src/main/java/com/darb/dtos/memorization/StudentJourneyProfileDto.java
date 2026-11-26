package com.darb.dtos.memorization;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** Mosque-visible journey summary of one student. Deliberately carries no assessment detail. */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StudentJourneyProfileDto {

    private UUID studentId;
    private String displayName;
    private List<JourneyCircleDto> circles;
    private int furthestPage;
    private int pagesComplete;
    private int halvesAssessed;
    private LocalDate lastSessionDate;
    private List<Achievement> achievements;
    private List<RecentAttempt> recent;

    public record Achievement(UUID id, String type, String title, String description, LocalDate awardedDate) {
    }

    public record RecentAttempt(LocalDate sessionDate, int page, String half) {
    }
}
