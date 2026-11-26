package com.darb.services;

import com.darb.dtos.memorization.JourneyCircleDto;
import com.darb.dtos.memorization.PeerJourneyMarkerDto;
import com.darb.dtos.memorization.PeerJourneyMarkersResponse;
import com.darb.dtos.memorization.StudentJourneyProfileDto;
import com.darb.entities.Achievement;
import com.darb.entities.Student;
import com.darb.entities.enums.EnrollmentStatus;
import com.darb.exceptions.ResourceNotFoundException;
import com.darb.repositories.AchievementRepository;
import com.darb.repositories.ActiveCircleRef;
import com.darb.repositories.AssessedHalf;
import com.darb.repositories.EnrollmentRepository;
import com.darb.repositories.MemorizationAttemptRepository;
import com.darb.repositories.StudentRepository;
import com.darb.security.MosqueAccessService;
import com.darb.services.JourneyProgressCalculator.JourneyProgress;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class JourneyPeerService {

    private static final String NO_LANDMARK = "0";
    private static final int RECENT_ATTEMPT_LIMIT = 10;

    private static final Comparator<AssessedHalf> MOST_RECENT_FIRST = Comparator
            .comparing(AssessedHalf::sessionDate, Comparator.reverseOrder())
            .thenComparing(AssessedHalf::page, Comparator.reverseOrder())
            .thenComparing(AssessedHalf::half, Comparator.reverseOrder());

    private final StudentRepository studentRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final MemorizationAttemptRepository memorizationAttemptRepository;
    private final AchievementRepository achievementRepository;
    private final MosqueAccessService mosqueAccessService;
    private final JourneyProgressCalculator progressCalculator;

    /**
     * Lists every active student of the viewer's mosque. The caller needs access to the viewer student only,
     * so parents (linked to the viewer) can load the whole-mosque map.
     */
    @Transactional(readOnly = true)
    public PeerJourneyMarkersResponse listPeerMarkers(UUID callerId, UUID viewerStudentId) {
        Student viewer = requireAccessibleViewer(callerId, viewerStudentId);
        List<Student> students = studentRepository.findWithUserByMosqueIdAndStatus(
                viewer.getMosque().getId(), EnrollmentStatus.ACTIVE);
        List<UUID> studentIds = students.stream().map(Student::getId).toList();

        Map<UUID, List<AssessedHalf>> attemptsByStudent = memorizationAttemptRepository
                .findAssessedHalvesByStudentIds(studentIds).stream()
                .collect(Collectors.groupingBy(AssessedHalf::studentId));
        Map<UUID, List<JourneyCircleDto>> circlesByStudent = circlesByStudent(studentIds);

        List<PeerJourneyMarkerDto> markers = students.stream()
                .map(student -> {
                    int furthestPage = progressCalculator
                            .compute(attemptsByStudent.getOrDefault(student.getId(), List.of()))
                            .furthestPage();
                    return PeerJourneyMarkerDto.builder()
                            .studentId(student.getId())
                            .displayName(student.getUser().getFullName())
                            .landmarkKey(furthestPage == 0 ? NO_LANDMARK : String.valueOf(furthestPage))
                            .self(student.getId().equals(viewerStudentId))
                            .circles(circlesByStudent.getOrDefault(student.getId(), List.of()))
                            .build();
                })
                .toList();
        return PeerJourneyMarkersResponse.builder().markers(markers).build();
    }

    @Transactional(readOnly = true)
    public StudentJourneyProfileDto getProfile(UUID callerId, UUID studentId, UUID viewerStudentId) {
        Student viewer = requireAccessibleViewer(callerId, viewerStudentId);
        Student target = studentRepository.findById(studentId)
                .filter(s -> s.getMosque().getId().equals(viewer.getMosque().getId()))
                .filter(s -> s.getStatus() == EnrollmentStatus.ACTIVE)
                .orElseThrow(() -> new ResourceNotFoundException("Student", "id", studentId));

        List<AssessedHalf> attempts = memorizationAttemptRepository
                .findAssessedHalvesByStudentIds(List.of(target.getId()));
        JourneyProgress progress = progressCalculator.compute(attempts);

        return StudentJourneyProfileDto.builder()
                .studentId(target.getId())
                .displayName(target.getUser().getFullName())
                .circles(circlesByStudent(List.of(target.getId())).getOrDefault(target.getId(), List.of()))
                .furthestPage(progress.furthestPage())
                .pagesComplete(progress.pagesComplete())
                .halvesAssessed(progress.halvesAssessed())
                .lastSessionDate(attempts.stream()
                        .map(AssessedHalf::sessionDate)
                        .max(Comparator.naturalOrder())
                        .orElse(null))
                .achievements(achievementRepository.findByStudentId(target.getId()).stream()
                        .sorted(Comparator.comparing(
                                Achievement::getAwardedDate,
                                Comparator.nullsLast(Comparator.<LocalDate>reverseOrder())))
                        .map(a -> new StudentJourneyProfileDto.Achievement(
                                a.getId(), a.getType().name(), a.getTitle(), a.getDescription(),
                                a.getAwardedDate()))
                        .toList())
                .recent(attempts.stream()
                        .sorted(MOST_RECENT_FIRST)
                        .limit(RECENT_ATTEMPT_LIMIT)
                        .map(a -> new StudentJourneyProfileDto.RecentAttempt(
                                a.sessionDate(), a.page(), a.half().name()))
                        .toList())
                .build();
    }

    private Student requireAccessibleViewer(UUID callerId, UUID viewerStudentId) {
        Student viewer = studentRepository.findById(viewerStudentId)
                .orElseThrow(() -> new ResourceNotFoundException("Student", "id", viewerStudentId));
        mosqueAccessService.assertCanAccessStudent(callerId, viewer);
        return viewer;
    }

    private Map<UUID, List<JourneyCircleDto>> circlesByStudent(Collection<UUID> studentIds) {
        return enrollmentRepository
                .findCircleRefsByStudentIdsAndStatus(studentIds, EnrollmentStatus.ACTIVE).stream()
                .collect(Collectors.groupingBy(
                        ActiveCircleRef::studentId,
                        Collectors.mapping(ref -> new JourneyCircleDto(ref.circleId(), ref.circleName()),
                                Collectors.toList())));
    }
}
