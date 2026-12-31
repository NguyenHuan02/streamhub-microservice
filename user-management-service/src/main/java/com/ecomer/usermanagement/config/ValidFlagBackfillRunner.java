package com.ecomer.usermanagement.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.security.SecureRandom;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Startup integrity runner for the users table:
 * 1. Syncs valid_flag:
 *    - 1 = ACTIVE
 *    - 2 = SOFT_DELETED (never overwritten)
 *    - 3 = LOCKED (is_active = false and valid_flag <> 2)
 * 2. Backfills immutable random 10-digit numeric user_uid for every existing account
 *    that does not yet have one.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class ValidFlagBackfillRunner implements CommandLineRunner {

    private static final SecureRandom UID_RANDOM = new SecureRandom();
    private final JdbcTemplate jdbcTemplate;

    @Override
    public void run(String... args) {
        try {
            int lockedSynced = jdbcTemplate.update(
                    "UPDATE users SET valid_flag = 3 WHERE (valid_flag IS NULL OR valid_flag = 1) AND is_active = false");
            int activeBackfilled = jdbcTemplate.update(
                    "UPDATE users SET valid_flag = 1 WHERE valid_flag IS NULL");
            if (lockedSynced > 0 || activeBackfilled > 0) {
                log.info("[VALID-FLAG] Synced locked(3)={} and active(1)={} user rows.", lockedSynced, activeBackfilled);
            }

            List<String> existingUids = jdbcTemplate.queryForList(
                    "SELECT user_uid FROM users WHERE user_uid IS NOT NULL AND TRIM(user_uid) <> ''", String.class);
            Set<String> usedUids = new HashSet<>(existingUids);

            List<Long> missingUidUserIds = jdbcTemplate.queryForList(
                    "SELECT id FROM users WHERE user_uid IS NULL OR TRIM(user_uid) = ''", Long.class);
            int uidBackfilled = 0;
            for (Long userId : missingUidUserIds) {
                String uid = nextUniqueUid(usedUids);
                usedUids.add(uid);
                jdbcTemplate.update("UPDATE users SET user_uid = ? WHERE id = ? AND (user_uid IS NULL OR TRIM(user_uid) = '')", uid, userId);
                uidBackfilled++;
            }
            if (uidBackfilled > 0) {
                log.info("[USER-UID] Backfilled immutable 10-digit user_uid for {} existing accounts.", uidBackfilled);
            }
        } catch (Exception ex) {
            log.warn("[VALID-FLAG / USER-UID] Backfill skipped: {}", ex.getMessage());
        }
    }

    private String nextUniqueUid(Set<String> usedUids) {
        for (int attempt = 0; attempt < 100; attempt++) {
            long num = 1_000_000_000L + Math.floorMod(UID_RANDOM.nextLong(), 9_000_000_000L);
            String candidate = String.valueOf(num);
            if (!usedUids.contains(candidate)) {
                return candidate;
            }
        }
        throw new IllegalStateException("Failed to allocate unique 10-digit user_uid during backfill");
    }
}
