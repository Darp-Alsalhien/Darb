package com.darb.repositories;

import com.darb.entities.Encouragement;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface EncouragementRepository extends JpaRepository<Encouragement, UUID> {
    List<Encouragement> findTop20ByStudentIdOrderByCreatedAtDesc(UUID studentId);
    long countByParentIdAndStudentIdAndCreatedAtGreaterThanEqual(UUID parentUserId, UUID studentId, Instant since);
}
