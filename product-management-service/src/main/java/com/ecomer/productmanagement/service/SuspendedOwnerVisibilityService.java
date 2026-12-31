package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.Property;
import com.ecomer.productmanagement.repository.PropertyRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.*;

/**
 * Real-time visibility guard that checks which Host/Owner accounts are currently locked
 * (valid_flag = 3 / is_active = false) or soft-deleted (valid_flag = 2) in user-management-service.
 *
 * Whenever a Host/Owner is locked, all of their OTA marketplace listings are immediately hidden
 * from public storefront feeds, search, AI concierge, hotel showcase, and bookings without
 * destroying each listing's own isListedOnline toggle. As soon as the Host/Owner is reactivated
 * (valid_flag = 1 / is_active = true), their online listings automatically reappear.
 */
@Slf4j
@Service
public class SuspendedOwnerVisibilityService {

    private static final long CACHE_TTL_MS = 2_000L; // 2s TTL -> near-instant visibility sync on lock/unlock

    @Value("${app.user-service-url:http://localhost:8081/api/v1}")
    private String userServiceUrl;

    private final RestTemplate restTemplate;
    private volatile Snapshot cachedSnapshot = Snapshot.EMPTY;
    private volatile long lastFetchedAt = 0L;

    public SuspendedOwnerVisibilityService() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(1500);
        factory.setReadTimeout(2000);
        this.restTemplate = new RestTemplate(factory);
    }

    public static final class Snapshot {
        public static final Snapshot EMPTY = new Snapshot(Collections.emptySet(), Collections.emptySet(), Collections.emptySet());
        public final Set<Long> agentIds;
        public final Set<Long> propertyIds;
        public final Set<String> propertyNames;

        public Snapshot(Set<Long> agentIds, Set<Long> propertyIds, Set<String> propertyNames) {
            this.agentIds = agentIds;
            this.propertyIds = propertyIds;
            this.propertyNames = propertyNames;
        }

        public boolean isEmpty() {
            return agentIds.isEmpty() && propertyIds.isEmpty() && propertyNames.isEmpty();
        }
    }

    @SuppressWarnings("unchecked")
    public Snapshot getSnapshot() {
        long now = System.currentTimeMillis();
        if (now - lastFetchedAt < CACHE_TTL_MS) {
            return cachedSnapshot;
        }
        synchronized (this) {
            if (System.currentTimeMillis() - lastFetchedAt < CACHE_TTL_MS) {
                return cachedSnapshot;
            }
            try {
                String url = userServiceUrl + "/users/public/suspended-owners";
                Map<String, Object> body = restTemplate.getForObject(url, Map.class);
                if (body != null) {
                    Set<Long> agentIds = parseLongSet(body.get("agentIds"));
                    Set<Long> propertyIds = parseLongSet(body.get("propertyIds"));
                    Set<String> propertyNames = parseStringSet(body.get("propertyNames"));
                    cachedSnapshot = new Snapshot(agentIds, propertyIds, propertyNames);
                    lastFetchedAt = System.currentTimeMillis();
                }
            } catch (Exception ex) {
                log.debug("[OWNER-VISIBILITY] Could not refresh suspended-owners snapshot from {}: {}", userServiceUrl, ex.getMessage());
                // Back off briefly while keeping last known snapshot
                lastFetchedAt = System.currentTimeMillis();
            }
            return cachedSnapshot;
        }
    }

    public boolean isPropertyOwnerSuspended(Property prop) {
        if (prop == null) return false;
        Snapshot snap = getSnapshot();
        if (snap.isEmpty()) return false;
        if (prop.getAgentId() != null && snap.agentIds.contains(prop.getAgentId())) {
            return true;
        }
        if (prop.getId() != null && snap.propertyIds.contains(prop.getId())) {
            return true;
        }
        if (prop.getAgentId() == null && prop.getName() != null && !prop.getName().isBlank()) {
            return snap.propertyNames.contains(prop.getName().trim().toLowerCase(Locale.ROOT));
        }
        return false;
    }

    public Set<Long> resolveSuspendedPropertyIds(List<Property> properties) {
        Snapshot snap = getSnapshot();
        if (snap.isEmpty()) {
            return Collections.emptySet();
        }
        Set<Long> suspendedPropIds = new HashSet<>(snap.propertyIds);
        if (properties != null) {
            for (Property p : properties) {
                if (p != null && p.getId() != null && isPropertyOwnerSuspended(p)) {
                    suspendedPropIds.add(p.getId());
                }
            }
        }
        return suspendedPropIds;
    }

    public boolean isPropertyIdSuspended(Long propertyId, PropertyRepository propertyRepository) {
        if (propertyId == null) return false;
        Snapshot snap = getSnapshot();
        if (snap.isEmpty()) return false;
        if (snap.propertyIds.contains(propertyId)) return true;
        return propertyRepository.findById(propertyId)
                .map(this::isPropertyOwnerSuspended)
                .orElse(false);
    }

    private Set<Long> parseLongSet(Object raw) {
        if (!(raw instanceof Collection<?> col) || col.isEmpty()) {
            return Collections.emptySet();
        }
        Set<Long> result = new HashSet<>();
        for (Object item : col) {
            if (item instanceof Number n) {
                result.add(n.longValue());
            } else if (item != null) {
                try {
                    result.add(Long.parseLong(String.valueOf(item).trim()));
                } catch (NumberFormatException ignored) {}
            }
        }
        return Collections.unmodifiableSet(result);
    }

    private Set<String> parseStringSet(Object raw) {
        if (!(raw instanceof Collection<?> col) || col.isEmpty()) {
            return Collections.emptySet();
        }
        Set<String> result = new HashSet<>();
        for (Object item : col) {
            if (item != null) {
                String s = String.valueOf(item).trim().toLowerCase(Locale.ROOT);
                if (!s.isEmpty()) result.add(s);
            }
        }
        return Collections.unmodifiableSet(result);
    }
}
