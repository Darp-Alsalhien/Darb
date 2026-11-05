package com.darb.repositories;

import java.util.UUID;

/** A student's active enrollment reduced to the circle identity. */
public record ActiveCircleRef(UUID studentId, UUID circleId, String circleName) {
}
