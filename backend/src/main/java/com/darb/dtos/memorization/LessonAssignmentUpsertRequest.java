package com.darb.dtos.memorization;

import jakarta.validation.constraints.NotNull;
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
public class LessonAssignmentUpsertRequest {

    @NotNull
    private UUID circleId;

    /** Half mode: non-empty. Ayah mode: empty or omitted. Validated in service (XOR). */
    private List<String> halfPageIds;

    private Integer surahFrom;
    private Integer ayahFrom;
    private Integer surahTo;
    private Integer ayahTo;

    private String note;
}
