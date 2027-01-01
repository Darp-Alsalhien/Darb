package com.darb.dtos.journey;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record JuzUpdateRequest(@NotNull @Min(0) @Max(30) Integer memorizedJuz) {
}
