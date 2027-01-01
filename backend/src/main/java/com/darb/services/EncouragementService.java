package com.darb.services;

import com.darb.dtos.encouragement.EncouragementCreateRequest;
import com.darb.dtos.encouragement.EncouragementResponse;
import com.darb.entities.Encouragement;
import com.darb.entities.Student;
import com.darb.entities.User;
import com.darb.exceptions.BadRequestException;
import com.darb.exceptions.ResourceNotFoundException;
import com.darb.repositories.EncouragementRepository;
import com.darb.repositories.ParentStudentRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.UserRepository;
import com.darb.scoring.JourneyScoring;
import com.darb.security.MosqueAccessService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class EncouragementService {

    private static final int DAILY_LIMIT = 5;

    private final EncouragementRepository encouragementRepository;
    private final StudentRepository studentRepository;
    private final ParentStudentRepository parentStudentRepository;
    private final UserRepository userRepository;
    private final MosqueAccessService mosqueAccessService;

    @Transactional(readOnly = true)
    public List<EncouragementResponse> findByStudentId(UUID callerId, UUID studentId) {
        mosqueAccessService.assertCanAccessStudent(callerId, studentId);
        return encouragementRepository.findTop20ByStudentIdOrderByCreatedAtDesc(studentId).stream()
                .map(this::toResponse)
                .toList();
    }

    /** The controller restricts this to parents; the access check restricts it to their own child. */
    @Transactional
    public EncouragementResponse create(UUID parentUserId, EncouragementCreateRequest request) {
        Student student = studentRepository.findById(request.studentId())
                .orElseThrow(() -> new ResourceNotFoundException("Student", "id", request.studentId()));
        mosqueAccessService.assertCanAccessStudent(parentUserId, student);
        User parent = userRepository.findById(parentUserId)
                .orElseThrow(() -> new ResourceNotFoundException("User", "id", parentUserId));

        // Row lock so concurrent requests cannot slip past the daily limit.
        parentStudentRepository.lockLink(parentUserId, student.getId());
        ZoneId zone = JourneyScoring.zone(student.getMosque().getTimezone());
        Instant dayStart = LocalDate.now(zone).atStartOfDay(zone).toInstant();
        if (encouragementRepository.countByParentIdAndStudentIdAndCreatedAtGreaterThanEqual(
                parentUserId, student.getId(), dayStart) >= DAILY_LIMIT) {
            throw new BadRequestException("Daily encouragement limit reached for this student");
        }

        Encouragement encouragement = Encouragement.builder()
                .parent(parent)
                .student(student)
                .code(request.code())
                .build();
        return toResponse(encouragementRepository.save(encouragement));
    }

    private EncouragementResponse toResponse(Encouragement encouragement) {
        return new EncouragementResponse(
                encouragement.getId(),
                encouragement.getStudent().getId(),
                encouragement.getCode(),
                encouragement.getParent().getFullName(),
                encouragement.getCreatedAt());
    }
}
