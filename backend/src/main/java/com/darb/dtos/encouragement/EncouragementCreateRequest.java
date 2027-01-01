package com.darb.dtos.encouragement;

import com.darb.entities.enums.EncouragementCode;
import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record EncouragementCreateRequest(@NotNull UUID studentId, @NotNull EncouragementCode code) {
}
