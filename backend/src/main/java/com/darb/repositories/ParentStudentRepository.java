package com.darb.repositories;

import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

import com.darb.entities.ParentStudent;

import java.util.List;
import java.util.UUID;

public interface ParentStudentRepository extends JpaRepository<ParentStudent, UUID>, JpaSpecificationExecutor<ParentStudent> {
    List<ParentStudent> findByParentId(UUID parentUserId);
    List<ParentStudent> findByStudentId(UUID studentId);
    Page<ParentStudent> findByMosqueId(UUID mosqueId, Pageable pageable);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select ps from ParentStudent ps where ps.parent.id = :parentUserId and ps.student.id = :studentId")
    List<ParentStudent> lockLink(UUID parentUserId, UUID studentId);
}
