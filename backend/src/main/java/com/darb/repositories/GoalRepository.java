package com.darb.repositories;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import com.darb.entities.Goal;
import com.darb.entities.enums.GoalStatus;
import com.darb.scoring.GoalEntry;

import java.util.List;
import java.util.UUID;

public interface GoalRepository extends JpaRepository<Goal, UUID>, JpaSpecificationExecutor<Goal> {
    List<Goal> findByStudentId(UUID studentId);
    List<Goal> findByCircleId(UUID circleId);
    List<Goal> findByStatus(GoalStatus status);
    Page<Goal> findByStudentId(UUID studentId, Pageable pageable);
    Page<Goal> findByStudent_MosqueId(UUID mosqueId, Pageable pageable);

    @Query("""
            select new com.darb.scoring.GoalEntry(g.student.id, g.dueDate, g.completedDate, g.updatedAt)
            from Goal g where g.student.id = :studentId and g.status = :status
            """)
    List<GoalEntry> findEntriesByStudent(UUID studentId, GoalStatus status);

    @Query("""
            select new com.darb.scoring.GoalEntry(g.student.id, g.dueDate, g.completedDate, g.updatedAt)
            from Goal g where g.circle.id = :circleId and g.status = :status
            """)
    List<GoalEntry> findEntriesByCircle(UUID circleId, GoalStatus status);
}
