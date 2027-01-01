package com.darb.services;

import com.darb.dtos.journey.JourneyResponse;
import com.darb.dtos.journey.LeaderboardResponse;
import com.darb.entities.Circle;
import com.darb.entities.Goal;
import com.darb.entities.Student;
import com.darb.entities.enums.AttendanceStatus;
import com.darb.entities.enums.EnrollmentStatus;
import com.darb.entities.enums.GoalStatus;
import com.darb.entities.enums.PathWorld;
import com.darb.entities.enums.UserRole;
import com.darb.exceptions.BadRequestException;
import com.darb.exceptions.ForbiddenException;
import com.darb.exceptions.ResourceNotFoundException;
import com.darb.repositories.AttendanceRepository;
import com.darb.repositories.CircleRepository;
import com.darb.repositories.EnrollmentRepository;
import com.darb.repositories.EnrollmentRepository.ActiveStudent;
import com.darb.repositories.GoalRepository;
import com.darb.repositories.MemorizationProgressRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.UserRepository;
import com.darb.scoring.AttendanceEntry;
import com.darb.scoring.GoalEntry;
import com.darb.scoring.JourneyScoring;
import com.darb.scoring.RecitationEntry;
import com.darb.security.MosqueAccessService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

@Service
@RequiredArgsConstructor
public class JourneyService {

    private static final int TOTAL_JUZ = 30;
    private static final int HISTORY_WEEKS = 8;

    private final StudentRepository studentRepository;
    private final CircleRepository circleRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final AttendanceRepository attendanceRepository;
    private final MemorizationProgressRepository memorizationProgressRepository;
    private final GoalRepository goalRepository;
    private final UserRepository userRepository;
    private final MosqueAccessService mosqueAccessService;
    private final StudentService studentService;

    @Transactional(readOnly = true)
    public JourneyResponse findByStudentId(UUID callerId, UUID studentId) {
        Student student = findStudentOrThrow(studentId);
        mosqueAccessService.assertCanAccessStudent(callerId, student);
        return toResponse(student);
    }

    /** The controller restricts this to staff; the access check restricts it to their mosque. */
    @Transactional
    public JourneyResponse updateMemorizedJuz(UUID callerId, UUID studentId, int memorizedJuz) {
        Student student = findStudentOrThrow(studentId);
        mosqueAccessService.assertCanAccessStudent(callerId, student);
        student.setMemorizedJuz(memorizedJuz);
        return toResponse(studentRepository.save(student));
    }

    /** The controller restricts this to students; only the caller's own record is changed. */
    @Transactional
    public JourneyResponse updateMyWorld(UUID callerId, String world) {
        Student student = studentService.findByUserId(callerId);
        student.setPathWorld(parseWorld(world));
        return toResponse(studentRepository.save(student));
    }

    private PathWorld parseWorld(String world) {
        return Arrays.stream(PathWorld.values())
                .filter(w -> w.name().equals(world))
                .findFirst()
                .orElseThrow(() -> new BadRequestException("world must be one of " + Arrays.toString(PathWorld.values())));
    }

    @Transactional(readOnly = true)
    public LeaderboardResponse leaderboard(UUID callerId, UUID circleId, UUID studentId) {
        Circle circle = circleRepository.findById(circleId)
                .orElseThrow(() -> new ResourceNotFoundException("Circle", "id", circleId));
        UserRole role = userRepository.findById(callerId)
                .orElseThrow(() -> new ResourceNotFoundException("User", "id", callerId))
                .getRole();
        List<ActiveStudent> students = enrollmentRepository.findStudentsByCircle(circleId, EnrollmentStatus.ACTIVE);
        UUID me = resolveMe(callerId, role, circle, students, studentId);
        boolean staff = role != UserRole.STUDENT && role != UserRole.PARENT;

        ZoneId zone = JourneyScoring.zone(circle.getMosque().getTimezone());
        LocalDate monday = JourneyScoring.weekStart(LocalDate.now(zone));
        LocalDate sunday = monday.plusDays(6);
        List<JourneyScoring.Award> awards = JourneyScoring.awards(
                        attendanceRepository.findEntriesByCircle(circleId, monday, sunday),
                        memorizationProgressRepository.findEntriesByCircle(circleId, monday, sunday),
                        goalRepository.findEntriesByCircle(circleId, GoalStatus.COMPLETED),
                        zone)
                .stream()
                // Goals are loaded regardless of date, so the week is applied here.
                .filter(a -> JourneyScoring.weekStart(a.date()).equals(monday))
                .toList();

        Map<UUID, ActiveStudent> byId = students.stream()
                .collect(Collectors.toMap(ActiveStudent::studentId, Function.identity()));
        List<JourneyScoring.Rank> ranks = JourneyScoring.rank(
                students.stream().map(ActiveStudent::studentId).toList(), awards);

        List<LeaderboardResponse.Entry> top = ranks.stream()
                .limit(3)
                .map(r -> new LeaderboardResponse.Entry(
                        r.rank(),
                        JourneyScoring.displayName(byId.get(r.studentId()).fullName()),
                        r.points(),
                        r.studentId().equals(me)))
                .toList();
        LeaderboardResponse.Me mine = ranks.stream()
                .filter(r -> r.studentId().equals(me))
                .findFirst()
                .map(r -> new LeaderboardResponse.Me(r.rank(), r.points()))
                .orElse(null);
        List<LeaderboardResponse.StaffEntry> all = !staff ? null : ranks.stream()
                .map(r -> new LeaderboardResponse.StaffEntry(
                        r.rank(),
                        r.studentId(),
                        byId.get(r.studentId()).fullName(),
                        JourneyScoring.displayName(byId.get(r.studentId()).fullName()),
                        r.points()))
                .toList();

        int target = students.size() * JourneyScoring.CHALLENGE_POINTS_PER_STUDENT;
        int current = ranks.stream().mapToInt(JourneyScoring.Rank::points).sum();
        return new LeaderboardResponse(
                circleId, monday, sunday, students.size(), top, mine,
                new LeaderboardResponse.Challenge(target, current, target > 0 && current >= target),
                all);
    }

    /** Applies the leaderboard access rules and returns the student to report as "me", if any. */
    private UUID resolveMe(UUID callerId, UserRole role, Circle circle,
                           List<ActiveStudent> students, UUID studentId) {
        switch (role) {
            case STUDENT -> {
                ActiveStudent own = students.stream()
                        .filter(s -> s.userId().equals(callerId))
                        .findFirst()
                        .orElseThrow(() -> new ForbiddenException("Access denied to this circle"));
                if (studentId != null && !studentId.equals(own.studentId())) {
                    throw new ForbiddenException("Access denied to this student");
                }
                return own.studentId();
            }
            case PARENT -> {
                if (studentId == null) {
                    throw new ForbiddenException("Access denied to this circle");
                }
                mosqueAccessService.assertCanAccessStudent(callerId, studentId);
                if (students.stream().noneMatch(s -> s.studentId().equals(studentId))) {
                    throw new ForbiddenException("Access denied to this circle");
                }
                return studentId;
            }
            default -> {
                mosqueAccessService.assertCanAccessMosque(callerId, circle.getMosque().getId());
                return studentId;
            }
        }
    }

    private JourneyResponse toResponse(Student student) {
        ZoneId zone = JourneyScoring.zone(student.getMosque().getTimezone());
        LocalDate monday = JourneyScoring.weekStart(LocalDate.now(zone));

        List<AttendanceEntry> attendance = attendanceRepository.findEntriesByStudent(student.getId());
        List<RecitationEntry> recitations = memorizationProgressRepository.findEntriesByStudent(student.getId())
                .stream()
                .filter(RecitationEntry::counts)
                .toList();
        List<GoalEntry> goals = goalRepository.findEntriesByStudent(student.getId(), GoalStatus.COMPLETED);
        List<JourneyScoring.Award> awards = JourneyScoring.awards(attendance, recitations, goals, zone);

        int totalPoints = JourneyScoring.total(awards);
        JourneyScoring.Streak streak = JourneyScoring.streak(attendance);
        int juz = student.getMemorizedJuz() == null ? 0 : student.getMemorizedJuz();

        List<AttendanceEntry> thisWeek = attendance.stream()
                .filter(a -> JourneyScoring.weekStart(a.sessionDate()).equals(monday))
                .toList();
        JourneyResponse.Week week = new JourneyResponse.Week(
                monday,
                monday.plusDays(6),
                JourneyScoring.weekTotal(awards, monday),
                (int) thisWeek.stream().filter(a -> JourneyScoring.attendancePoints(a.status()) > 0).count(),
                (int) thisWeek.stream()
                        .filter(a -> a.status() != AttendanceStatus.HOLIDAY)
                        .count(),
                (int) recitations.stream()
                        .filter(r -> JourneyScoring.weekStart(r.sessionDate()).equals(monday))
                        .count());

        List<JourneyResponse.HistoryPoint> history = IntStream.range(0, HISTORY_WEEKS)
                .mapToObj(i -> monday.minusWeeks(HISTORY_WEEKS - 1L - i))
                .map(start -> new JourneyResponse.HistoryPoint(start, JourneyScoring.weekTotal(awards, start)))
                .toList();

        return new JourneyResponse(
                student.getId(),
                student.getUser().getFullName(),
                juz,
                TOTAL_JUZ,
                totalPoints,
                JourneyScoring.level(totalPoints),
                streak.current(),
                streak.longest(),
                week,
                history,
                JourneyScoring.badges(attendance, recitations, goals, awards, monday, juz),
                nextGoal(student.getId()),
                circles(student.getId()),
                student.getPathWorld());
    }

    /** The open goal due soonest; goals without a due date come last. */
    private JourneyResponse.NextGoal nextGoal(UUID studentId) {
        return goalRepository.findByStudentId(studentId).stream()
                .filter(g -> g.getStatus() == GoalStatus.IN_PROGRESS || g.getStatus() == GoalStatus.OVERDUE)
                .min(Comparator.comparing(Goal::getDueDate, Comparator.nullsLast(Comparator.naturalOrder()))
                        .thenComparing(Goal::getCreatedAt))
                .map(g -> new JourneyResponse.NextGoal(g.getId(), g.getTitle(), g.getDueDate()))
                .orElse(null);
    }

    private List<JourneyResponse.CircleRef> circles(UUID studentId) {
        return enrollmentRepository.findByStudentId(studentId).stream()
                .filter(e -> e.getStatus() == EnrollmentStatus.ACTIVE)
                .map(e -> new JourneyResponse.CircleRef(e.getCircle().getId(), e.getCircle().getName()))
                .sorted(Comparator.comparing(JourneyResponse.CircleRef::name))
                .toList();
    }

    private Student findStudentOrThrow(UUID studentId) {
        return studentRepository.findById(studentId)
                .orElseThrow(() -> new ResourceNotFoundException("Student", "id", studentId));
    }
}
