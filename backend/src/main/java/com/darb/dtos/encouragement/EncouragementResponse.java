package com.darb.dtos.encouragement;

import com.darb.entities.enums.EncouragementCode;

import java.time.Instant;
import java.util.UUID;

public record EncouragementResponse(
        UUID id,
        UUID studentId,
        EncouragementCode code,
        String parentName,
        Instant createdAt) {
}
