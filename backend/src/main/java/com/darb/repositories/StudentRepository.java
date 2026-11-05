package com.darb.repositories;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.darb.entities.Student;
import com.darb.entities.enums.EnrollmentStatus;

import java.util.List;
import java.util.UUID;

public interface StudentRepository extends JpaRepository<Student, UUID>, JpaSpecificationExecutor<Student> {
    List<Student> findByUserId(UUID userId);
    List<Student> findByMosqueId(UUID mosqueId);
    Page<Student> findByMosqueId(UUID mosqueId, Pageable pageable);
    List<Student> findByStatus(EnrollmentStatus status);
    List<Student> findByStatusNot(EnrollmentStatus status);

    @Query("""
            SELECT s FROM Student s JOIN FETCH s.user u
            WHERE s.mosque.id = :mosqueId AND s.status = :status
            ORDER BY u.fullName, s.id
            """)
    List<Student> findWithUserByMosqueIdAndStatus(
            @Param("mosqueId") UUID mosqueId, @Param("status") EnrollmentStatus status);

    java.util.Optional<Student> findByParentInviteCode(String parentInviteCode);

    boolean existsByUserIdAndMosqueId(UUID userId, UUID mosqueId);
    boolean existsByUserIdAndMosqueIdAndStatus(UUID userId, UUID mosqueId, EnrollmentStatus status);
    List<Student> findByUserIdAndStatus(UUID userId, EnrollmentStatus status);
}
