package com.darb.repositories;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import com.darb.entities.Attendance;
import com.darb.scoring.AttendanceEntry;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface AttendanceRepository extends JpaRepository<Attendance, UUID>, JpaSpecificationExecutor<Attendance> {
    List<Attendance> findByEnrollmentId(UUID enrollmentId);
    List<Attendance> findByCircleId(UUID circleId);
    List<Attendance> findByCircleIdAndSessionDate(UUID circleId, LocalDate sessionDate);
    List<Attendance> findBySessionDate(LocalDate sessionDate);
    Page<Attendance> findByCircleId(UUID circleId, Pageable pageable);
    Page<Attendance> findByEnrollment_StudentId(UUID studentId, Pageable pageable);
    Page<Attendance> findByCircle_MosqueId(UUID mosqueId, Pageable pageable);

    @Query("""
            select new com.darb.scoring.AttendanceEntry(a.id, a.enrollment.student.id, a.sessionDate,
                a.scheduledStart, a.status, a.excuseSelfSubmitted)
            from Attendance a where a.enrollment.student.id = :studentId
            """)
    List<AttendanceEntry> findEntriesByStudent(UUID studentId);

    @Query("""
            select new com.darb.scoring.AttendanceEntry(a.id, a.enrollment.student.id, a.sessionDate,
                a.scheduledStart, a.status, a.excuseSelfSubmitted)
            from Attendance a where a.circle.id = :circleId and a.sessionDate between :from and :to
            """)
    List<AttendanceEntry> findEntriesByCircle(UUID circleId, LocalDate from, LocalDate to);
}
