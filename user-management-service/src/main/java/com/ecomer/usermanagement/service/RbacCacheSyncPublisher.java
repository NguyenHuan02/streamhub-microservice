package com.ecomer.usermanagement.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Arrays;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

/**
 * Pushes instant cache-invalidation signals to API Gateway and downstream services
 * whenever any role config or endpoint permission rule changes in DB.
 */
@Service
@Slf4j
public class RbacCacheSyncPublisher {

    @Value("${rbac.sync.targets:http://localhost:8080/api/v1/internal/rbac/refresh,http://localhost:8082/api/v1/internal/rbac/refresh}")
    private String syncTargets;

    @Value("${rbac.internal-secret:${jwt.secret}}")
    private String internalSecret;

    private final AtomicLong versionCounter = new AtomicLong(System.currentTimeMillis());
    private final RestTemplate restTemplate;

    public RbacCacheSyncPublisher() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(1500);
        factory.setReadTimeout(2000);
        this.restTemplate = new RestTemplate(factory);
    }

    public long getCurrentVersion() {
        return versionCounter.get();
    }

    public long bumpVersionAndNotify(String reason) {
        long newVersion = versionCounter.incrementAndGet();
        notifyRefreshAsync(reason, newVersion);
        return newVersion;
    }

    public void notifyRefreshAsync(String reason, long version) {
        if (syncTargets == null || syncTargets.isBlank()) {
            return;
        }
        List<String> urls = Arrays.stream(syncTargets.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toList());

        CompletableFuture.runAsync(() -> {
            HttpHeaders headers = new HttpHeaders();
            headers.set("X-Internal-Secret", internalSecret);
            headers.set("X-RBAC-Reason", reason != null ? reason : "db-update");
            headers.set("X-RBAC-Version", String.valueOf(version));
            HttpEntity<Void> entity = new HttpEntity<>(headers);

            for (String url : urls) {
                try {
                    restTemplate.exchange(url, HttpMethod.POST, entity, String.class);
                    log.info("[RBAC-SYNC] Notified {} (reason={}, version={})", url, reason, version);
                } catch (Exception ex) {
                    log.warn("[RBAC-SYNC] Failed to notify {} (will self-heal via poll): {}", url, ex.getMessage());
                }
            }
        });
    }
}
