package com.ecomer.jobservice.service;

import com.ecomer.jobservice.entity.JobLock;
import com.ecomer.jobservice.repository.JobLockRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.net.InetAddress;
import java.time.LocalDateTime;
import java.util.Optional;

/**
 * Distributed DB lease lock service to prevent overlapping runs of the same recurring job.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class JobLockService {

    private final JobLockRepository lockRepository;
    private static final String CACHED_NODE_NAME = resolveNodeNameOnce();

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public boolean tryAcquire(String lockName, int leaseSeconds) {
        LocalDateTime now = LocalDateTime.now();
        String owner = CACHED_NODE_NAME + ":" + Thread.currentThread().getName();
        try {
            Optional<JobLock> opt = lockRepository.findByIdForUpdate(lockName);
            if (opt.isPresent()) {
                JobLock existing = opt.get();
                if (existing.getLockedUntil().isAfter(now)) {
                    return false;
                }
                existing.setLockedBy(owner);
                existing.setLockedUntil(now.plusSeconds(leaseSeconds));
                lockRepository.save(existing);
                return true;
            }
            lockRepository.save(JobLock.builder()
                    .lockName(lockName)
                    .lockedBy(owner)
                    .lockedUntil(now.plusSeconds(leaseSeconds))
                    .build());
            return true;
        } catch (Exception e) {
            log.debug("[JOB-LOCK] Could not acquire lock {}: {}", lockName, e.getMessage());
            return false;
        }
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void release(String lockName) {
        lockRepository.findById(lockName).ifPresent(lock -> {
            lock.setLockedUntil(LocalDateTime.now().minusSeconds(1));
            lockRepository.save(lock);
        });
    }

    private static String resolveNodeNameOnce() {
        try {
            return InetAddress.getLocalHost().getHostName();
        } catch (Exception e) {
            return "job-node";
        }
    }
}
