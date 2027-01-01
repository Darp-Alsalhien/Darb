package com.darb.services;

import com.darb.dtos.achievement.AchievementCreateRequest;
import com.darb.dtos.achievement.AchievementResponse;
import com.darb.dtos.achievement.AchievementUpdateRequest;
import com.darb.entities.Achievement;
import com.darb.entities.Mosque;
import com.darb.entities.Student;
import com.darb.entities.User;
import com.darb.exceptions.BadRequestException;
import com.darb.exceptions.ResourceNotFoundException;
import com.darb.repositories.AchievementRepository;
import com.darb.repositories.MosqueRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.UserRepository;
import com.darb.security.MosqueAccessService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class AchievementService {

    private final AchievementRepository achievementRepository;
    private final StudentRepository studentRepository;
    private final MosqueRepository mosqueRepository;
    private final UserRepository userRepository;
    private final MosqueAccessService mosqueAccessService;

    @Transactional(readOnly = true)
    public Page<AchievementResponse> findAll(UUID callerId, Pageable pageable) {
        return mosqueAccessService.pageForCaller(
                callerId, pageable,
                mosqueId -> achievementRepository.findByMosqueId(mosqueId, pageable),
                achievementRepository::findAll
        ).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public AchievementResponse findById(UUID callerId, UUID id) {
        Achievement achievement = findEntityOrThrow(id);
        mosqueAccessService.assertCanAccessStudent(callerId, achievement.getStudent().getId());
        return toResponse(achievement);
    }

    @Transactional(readOnly = true)
    public Page<AchievementResponse> findByStudentId(UUID callerId, UUID studentId, Pageable pageable) {
        mosqueAccessService.assertCanAccessStudent(callerId, studentId);
        return achievementRepository.findByStudentId(studentId, pageable).map(this::toResponse);
    }

    @Transactional(readOnly = true)
    public Page<AchievementResponse> findByMosqueId(UUID callerId, UUID mosqueId, Pageable pageable) {
        mosqueAccessService.assertCanAccessMosque(callerId, mosqueId);
        return achievementRepository.findByMosqueId(mosqueId, pageable).map(this::toResponse);
    }

    @Transactional
    public AchievementResponse create(UUID callerId, AchievementCreateRequest request) {
        Student student = studentRepository.findById(request.getStudentId())
                .orElseThrow(() -> new ResourceNotFoundException("Student", "id", request.getStudentId()));
        mosqueAccessService.assertCanAccessStudent(callerId, student);
        Mosque mosque = mosqueRepository.findById(request.getMosqueId())
                .orElseThrow(() -> new ResourceNotFoundException("Mosque", "id", request.getMosqueId()));
        mosqueAccessService.assertCanAccessMosque(callerId, mosque.getId());
        if (!student.getMosque().getId().equals(mosque.getId())) {
            throw new BadRequestException("Student and mosque must match");
        }
        User awardedBy = userRepository.findById(request.getAwardedBy())
                .orElseThrow(() -> new ResourceNotFoundException("User", "id", request.getAwardedBy()));

        Achievement achievement = Achievement.builder()
                .student(student)
                .mosque(mosque)
                .type(request.getType())
                .title(request.getTitle())
                .description(request.getDescription())
                .badgeUrl(request.getBadgeUrl())
                .awardedBy(awardedBy)
                .awardedDate(request.getAwardedDate())
                .build();

        return toResponse(achievementRepository.save(achievement));
    }

    @Transactional
    public AchievementResponse update(UUID callerId, UUID id, AchievementUpdateRequest request) {
        Achievement achievement = findEntityOrThrow(id);
        mosqueAccessService.assertCanAccessStudent(callerId, achievement.getStudent());

        if (request.getTitle() != null) {
            achievement.setTitle(request.getTitle());
        }
        if (request.getDescription() != null) {
            achievement.setDescription(request.getDescription());
        }
        if (request.getBadgeUrl() != null) {
            achievement.setBadgeUrl(request.getBadgeUrl());
        }

        return toResponse(achievementRepository.save(achievement));
    }

    @Transactional
    public void delete(UUID callerId, UUID id) {
        Achievement achievement = findEntityOrThrow(id);
        mosqueAccessService.assertCanAccessStudent(callerId, achievement.getStudent());
        achievementRepository.deleteById(id);
    }

    private Achievement findEntityOrThrow(UUID id) {
        return achievementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Achievement", "id", id));
    }

    private AchievementResponse toResponse(Achievement achievement) {
        return AchievementResponse.builder()
                .id(achievement.getId())
                .studentId(achievement.getStudent().getId())
                .studentName(achievement.getStudent().getUser().getFullName())
                .mosqueId(achievement.getMosque().getId())
                .type(achievement.getType())
                .title(achievement.getTitle())
                .description(achievement.getDescription())
                .badgeUrl(achievement.getBadgeUrl())
                .awardedBy(achievement.getAwardedBy().getId())
                .awardedDate(achievement.getAwardedDate())
                .createdAt(achievement.getCreatedAt())
                .build();
    }
}
