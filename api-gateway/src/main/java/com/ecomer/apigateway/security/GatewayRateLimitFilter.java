package com.ecomer.apigateway.security;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Lightweight, zero-dependency Gateway Sliding-Window Rate Limiter.
 * Protects Auth endpoints against brute-force/OTP flooding, AI Concierge against quota abuse,
 * and Finance/Payment endpoints against automated scraping or burst abuse.
 */
@Slf4j
@Component
public class GatewayRateLimitFilter implements GlobalFilter, Ordered {

    @Value("${app.security.rate-limit.enabled:true}")
    private boolean enabled;

    @Value("${app.security.rate-limit.auth-per-minute:20}")
    private int authLimitPerMinute;

    @Value("${app.security.rate-limit.ai-per-minute:30}")
    private int aiLimitPerMinute;

    @Value("${app.security.rate-limit.finance-per-minute:60}")
    private int financeLimitPerMinute;

    @Value("${app.security.rate-limit.general-per-minute:400}")
    private int generalLimitPerMinute;

    private static final long WINDOW_MS = 60_000L;
    private final Map<String, WindowCounter> counters = new ConcurrentHashMap<>();

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        if (!enabled) {
            return chain.filter(exchange);
        }
        ServerHttpRequest request = exchange.getRequest();
        HttpMethod method = request.getMethod();
        if (HttpMethod.OPTIONS.equals(method)) {
            return chain.filter(exchange);
        }

        String path = request.getURI().getPath();
        if (path.startsWith("/actuator/health") || path.startsWith("/api/v1/internal/")) {
            return chain.filter(exchange);
        }

        String clientIp = extractClientIp(request);
        String bucket;
        int limit;

        if (HttpMethod.POST.equals(method) && (path.startsWith("/api/v1/auth/login")
                || path.startsWith("/api/v1/auth/register")
                || path.startsWith("/api/v1/auth/forgot-password")
                || path.startsWith("/api/v1/auth/reset-password"))) {
            bucket = "AUTH";
            limit = authLimitPerMinute;
        } else if (path.startsWith("/api/v1/ai/") || path.startsWith("/api/v1/stay-manager/ai-concierge/")) {
            bucket = "AI";
            limit = aiLimitPerMinute;
        } else if ((HttpMethod.POST.equals(method) || HttpMethod.PUT.equals(method))
                && (path.startsWith("/api/v1/finance/") || path.startsWith("/api/v1/payments"))) {
            bucket = "FINANCE";
            limit = financeLimitPerMinute;
        } else {
            bucket = "GENERAL";
            limit = generalLimitPerMinute;
        }

        if (!allowRequest(bucket + ":" + clientIp, limit)) {
            log.warn("[RATE-LIMIT] Exceeded {} limit ({}/min) for IP={} path={} {}",
                    bucket, limit, clientIp, method, path);
            return rejectTooManyRequests(exchange, limit);
        }

        return chain.filter(exchange);
    }

    public boolean allowRequest(String key, int limit) {
        long now = System.currentTimeMillis();
        WindowCounter wc = counters.compute(key, (k, existing) -> {
            if (existing == null || now - existing.windowStartMs >= WINDOW_MS) {
                return new WindowCounter(now, new AtomicInteger(1));
            }
            existing.count.incrementAndGet();
            return existing;
        });
        return wc.count.get() <= limit;
    }

    @Scheduled(fixedDelay = 120_000L)
    public void evictStaleWindows() {
        long cutoff = System.currentTimeMillis() - WINDOW_MS * 2;
        counters.entrySet().removeIf(e -> e.getValue().windowStartMs < cutoff);
    }

    private String extractClientIp(ServerHttpRequest request) {
        String forwarded = request.getHeaders().getFirst("X-Forwarded-For");
        if (forwarded != null && !forwarded.isBlank()) {
            return forwarded.split(",")[0].trim();
        }
        InetSocketAddress remote = request.getRemoteAddress();
        return remote != null && remote.getAddress() != null ? remote.getAddress().getHostAddress() : "unknown";
    }

    private Mono<Void> rejectTooManyRequests(ServerWebExchange exchange, int limit) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(HttpStatus.TOO_MANY_REQUESTS);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        response.getHeaders().set("Retry-After", "60");
        String json = String.format(
                "{\"timestamp\":%d,\"status\":429,\"error\":\"Too Many Requests\",\"message\":\"Bạn đã gửi quá nhiều yêu cầu (giới hạn %d lần/phút). Vui lòng thử lại sau ít phút.\"}",
                System.currentTimeMillis(), limit);
        DataBuffer buf = response.bufferFactory().wrap(json.getBytes(StandardCharsets.UTF_8));
        return response.writeWith(Mono.just(buf));
    }

    @Override
    public int getOrder() {
        return -150;
    }

    private record WindowCounter(long windowStartMs, AtomicInteger count) {}
}
