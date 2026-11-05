package com.darb.dtos.memorization;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PeerJourneyMarkerDto {

    private UUID studentId;
    private String displayName;
    /** Page number as string, or {@code "0"} when no fully assessed page. */
    private String landmarkKey;
    /** Named {@code self} so Jackson emits only {@code isSelf}, not a duplicate {@code self} key. */
    @JsonProperty("isSelf")
    private boolean self;
    /** The student's active enrollments; empty when none. */
    private List<JourneyCircleDto> circles;
}
