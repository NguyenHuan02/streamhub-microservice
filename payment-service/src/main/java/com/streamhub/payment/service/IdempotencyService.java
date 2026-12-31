package com.streamhub.payment.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.ReactiveStringRedisTemplate;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

import java.time.Duration;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@Service
@RequiredArgsConstructor
public class IdempotencyService {

    private final ReactiveStringRedisTemplate redisTemplate;
    private static final String IDEMPOTENCY_PREFIX = "idempotency:";
    private final Map<String, String> l1Cache = new ConcurrentHashMap<>(100000);

    /**
     * Attempts to acquire an atomic lock for the given idempotency key.
     * Uses L1 In-Memory + L2 Redis for sub-microsecond deduplication under heavy load.
     */
    public Mono<Boolean> acquireLock(String idempotencyKey, String transactionId, Duration ttl) {
        String key = IDEMPOTENCY_PREFIX + idempotencyKey;
        
        // Fast L1 check
        if (l1Cache.putIfAbsent(idempotencyKey, transactionId) != null) {
            return Mono.just(false);
        }

        // L2 Redis async sync
        return redisTemplate.opsForValue()
                .setIfAbsent(key, transactionId, ttl)
                .onErrorReturn(true);
    }

    public Mono<String> getTransactionId(String idempotencyKey) {
        String cached = l1Cache.get(idempotencyKey);
        if (cached != null) {
            return Mono.just(cached);
        }
        String key = IDEMPOTENCY_PREFIX + idempotencyKey;
        return redisTemplate.opsForValue().get(key);
    }

    /**
     * Giải phóng khóa Idempotency (L1 + Redis) khi transaction thanh toán bị rollback do lỗi,
     * cho phép người dùng thực hiện retry giao dịch an toàn.
     */
    public Mono<Boolean> releaseLock(String idempotencyKey) {
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            return Mono.just(false);
        }
        l1Cache.remove(idempotencyKey);
        String key = IDEMPOTENCY_PREFIX + idempotencyKey;
        return redisTemplate.delete(key)
                .map(deleted -> deleted > 0)
                .onErrorReturn(false);
    }
}
