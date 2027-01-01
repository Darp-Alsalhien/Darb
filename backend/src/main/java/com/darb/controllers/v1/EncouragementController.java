package com.darb.controllers.v1;

import com.darb.dtos.common.ApiResponse;
import com.darb.dtos.encouragement.EncouragementCreateRequest;
import com.darb.dtos.encouragement.EncouragementResponse;
import com.darb.services.EncouragementService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/encouragements")
@RequiredArgsConstructor
@Tag(name = "Encouragements", description = "Short fixed messages from parents to their children")
public class EncouragementController {

    private final EncouragementService encouragementService;

    @PostMapping
    @Operation(summary = "Encourage a child", description = "PARENT only, at most 5 per child per day.")
    @PreAuthorize("hasRole('PARENT')")
    public ResponseEntity<ApiResponse<EncouragementResponse>> create(
            Authentication authentication,
            @Valid @RequestBody EncouragementCreateRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.<EncouragementResponse>builder()
                        .success(true)
                        .message("Encouragement sent successfully")
                        .data(encouragementService.create((UUID) authentication.getPrincipal(), request))
                        .build());
    }

    @GetMapping("/student/{studentId}")
    @Operation(summary = "List a student's encouragements", description = "Newest 20.")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<ApiResponse<List<EncouragementResponse>>> findByStudent(
            Authentication authentication,
            @PathVariable UUID studentId) {
        return ResponseEntity.ok(ApiResponse.<List<EncouragementResponse>>builder()
                .success(true)
                .message("Encouragements retrieved successfully")
                .data(encouragementService.findByStudentId((UUID) authentication.getPrincipal(), studentId))
                .build());
    }
}
