package com.darb.repositories;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import com.darb.entities.MemorizationProgress;
import com.darb.scoring.RecitationEntry;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface MemorizationProgressRepository extends JpaRepository<MemorizationProgress, UUID>, JpaSpecificationExecutor<MemorizationProgress> {
    List<MemorizationProgress> findByStudentId(UUID studentId);
    List<MemorizationProgress> findByCircleId(UUID circleId);
    List<MemorizationProgress> findByTeacherId(UUID teacherId);
    List<MemorizationProgress> findByStudentIdAndCircleId(UUID studentId, UUID circleId);
    // The response carries the student's name: fetch it with the rows, not once per row.
    @Override
    @EntityGraph(attributePaths = "student.user", type = EntityGraph.EntityGraphType.LOAD)
    Optional<MemorizationProgress> findById(UUID id);
    @Override
    @EntityGraph(attributePaths = "student.user", type = EntityGraph.EntityGraphType.LOAD)
    Page<MemorizationProgress> findAll(Pageable pageable);
    @EntityGraph(attributePaths = "student.user", type = EntityGraph.EntityGraphType.LOAD)
    Page<MemorizationProgress> findByStudentId(UUID studentId, Pageable pageable);
    @EntityGraph(attributePaths = "student.user", type = EntityGraph.EntityGraphType.LOAD)
    Page<MemorizationProgress> findByCircleId(UUID circleId, Pageable pageable);
    @EntityGraph(attributePaths = "student.user", type = EntityGraph.EntityGraphType.LOAD)
    Page<MemorizationProgress> findByCircle_MosqueId(UUID mosqueId, Pageable pageable);

    @Query("""
            select new com.darb.scoring.RecitationEntry(m.student.id, m.circle.id, m.sessionDate,
                m.grade, m.selfReported, m.verifiedAt)
            from MemorizationProgress m where m.student.id = :studentId
            """)
    List<RecitationEntry> findEntriesByStudent(UUID studentId);

    @Query("""
            select new com.darb.scoring.RecitationEntry(m.student.id, m.circle.id, m.sessionDate,
                m.grade, m.selfReported, m.verifiedAt)
            from MemorizationProgress m where m.circle.id = :circleId and m.sessionDate between :from and :to
            """)
    List<RecitationEntry> findEntriesByCircle(UUID circleId, LocalDate from, LocalDate to);
}
