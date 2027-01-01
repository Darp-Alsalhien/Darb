package com.darb.controllers.v1;

import com.darb.dtos.common.ApiResponse;
import com.darb.dtos.journey.JourneyResponse;
import com.darb.dtos.journey.JuzUpdateRequest;
import com.darb.dtos.journey.LeaderboardResponse;
import com.darb.dtos.journey.WorldUpdateRequest;
import com.darb.services.JourneyService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/journey")
@RequiredArgsConstructor
@Tag(name = "Journey", description = "Student progress path, points and circle leaderboard")
public class JourneyController {

    private final JourneyService journeyService;

    @GetMapping("/student/{studentId}")
    @Operation(summary = "Get a student's journey",
            description = "Points, level, streaks, badges and weekly history derived from recorded activity.")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<ApiResponse<JourneyResponse>> findByStudent(
            Authentication authentication,
            @PathVariable UUID studentId) {
        return ResponseEntity.ok(ApiResponse.<JourneyResponse>builder()
                .success(true)
                .message("Journey retrieved successfully")
                .data(journeyService.findByStudentId((UUID) authentication.getPrincipal(), studentId))
                .build());
    }

    @GetMapping("/circle/{circleId}/leaderboard")
    @Operation(summary = "Get the weekly circle leaderboard",
            description = "Students see their own circle. Parents pass studentId of their child. Staff see everyone ranked.")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<ApiResponse<LeaderboardResponse>> leaderboard(
            Authentication authentication,
            @PathVariable UUID circleId,
            @RequestParam(required = false) UUID studentId) {
        return ResponseEntity.ok(ApiResponse.<LeaderboardResponse>builder()
                .success(true)
                .message("Leaderboard retrieved successfully")
                .data(journeyService.leaderboard((UUID) authentication.getPrincipal(), circleId, studentId))
                .build());
    }

    @PutMapping("/me/world")
    @Operation(summary = "Choose my path world",
            description = "STUDENT only. One of VALLEY, STARS, GARDEN, SEA, SUMMIT.")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<JourneyResponse>> updateMyWorld(
            Authentication authentication,
            @RequestBody WorldUpdateRequest request) {
        return ResponseEntity.ok(ApiResponse.<JourneyResponse>builder()
                .success(true)
                .message("Path world updated successfully")
                .data(journeyService.updateMyWorld((UUID) authentication.getPrincipal(), request.world()))
                .build());
    }

    @PutMapping("/student/{studentId}/juz")
    @Operation(summary = "Set a student's memorized juz count",
            description = "Accessible by SUPER_ADMIN, MOSQUE_ADMIN, TEACHER of the student's mosque.")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'MOSQUE_ADMIN', 'TEACHER')")
    public ResponseEntity<ApiResponse<JourneyResponse>> updateJuz(
            Authentication authentication,
            @PathVariable UUID studentId,
            @Valid @RequestBody JuzUpdateRequest request) {
        return ResponseEntity.ok(ApiResponse.<JourneyResponse>builder()
                .success(true)
                .message("Memorized juz updated successfully")
                .data(journeyService.updateMemorizedJuz(
                        (UUID) authentication.getPrincipal(), studentId, request.memorizedJuz()))
                .build());
    }
}
