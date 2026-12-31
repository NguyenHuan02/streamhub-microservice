package com.ecomer.jobservice.repository;

import com.ecomer.jobservice.entity.JobLock;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface JobLockRepository extends JpaRepository<JobLock, String> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT l FROM JobLock l WHERE l.lockName = :name")
    Optional<JobLock> findByIdForUpdate(@Param("name") String name);
}
