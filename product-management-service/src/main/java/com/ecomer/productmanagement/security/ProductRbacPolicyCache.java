package com.ecomer.productmanagement.security;

import jakarta.annotation.PostConstruct;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.util.AntPathMatcher;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestTemplate;

import java.util.*;
import java.util.stream.Collectors;

/**
 * 100% DB-Driven Defense-in-Depth RBAC Policy Cache for product-management-service.
 * Zero hardcoded ACTION_MAP or public path lists — mirrors the exact same live DB snapshot
 * from user-management-service used by API Gateway.
 */
@Service
@EnableScheduling
@Slf4j
public class ProductRbacPolicyCache {

    @Value("${user-service.url:http://localhost:8081}")
    private String userServiceUrl;

    @Value("${rbac.default-deny:true}")
    private boolean defaultDeny;

    private final AntPathMatcher pathMatcher = new AntPathMatcher();
    private final RestTemplate restTemplate;
    private volatile Snapshot snapshot = Snapshot.empty();

    public ProductRbacPolicyCache() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(2000);
        factory.setReadTimeout(3000);
        this.restTemplate = new RestTemplate(factory);
    }

    @PostConstruct
    public void init() {
        refreshNow();
    }

    @Scheduled(fixedDelay = 5_000)
    public void retryWhileEmpty() {
        if (!snapshot.loaded) {
            refreshNow();
        }
    }

    @Scheduled(fixedDelay = 30_000, initialDelay = 30_000)
    public void scheduledRefresh() {
        refreshNow();
    }

    public boolean refreshNow() {
        try {
            SnapshotPayload payload = restTemplate.getForObject(
                    userServiceUrl + "/api/v1/permissions/rbac-snapshot", SnapshotPayload.class);
            if (payload == null || payload.getEndpoints() == null) {
                return false;
            }
            this.snapshot = Snapshot.fromPayload(payload);
            log.info("[PRODUCT-RBAC] Synced DB snapshot v{}: {} endpoints, {} agentRoles, {} platformRoles",
                    snapshot.version, snapshot.endpoints.size(), snapshot.agentRoles.size(), snapshot.platformRoles.size());
            return true;
        } catch (Exception ex) {
            log.warn("[PRODUCT-RBAC] Could not load rbac-snapshot from {}: {}", userServiceUrl, ex.getMessage());
            return false;
        }
    }

    public Snapshot getSnapshot() {
        return snapshot;
    }

    public String normalizePath(String path) {
        if (path == null || path.isEmpty()) return "/";
        String p = path;
        if (p.startsWith("/api/v1/")) p = p.substring(7);
        else if (p.equals("/api/v1")) p = "/";
        int q = p.indexOf('?');
        if (q >= 0) p = p.substring(0, q);
        if (p.endsWith("/") && p.length() > 1) p = p.substring(0, p.length() - 1);
        return p;
    }

    public EndpointRule matchEndpoint(String method, String normalizedPath) {
        Snapshot snap = snapshot;
        if (!snap.loaded || snap.endpoints.isEmpty()) return null;
        String m = method != null ? method.toUpperCase() : "GET";

        List<EndpointRule> matches = new ArrayList<>();
        for (EndpointRule r : snap.endpoints) {
            if (!"*".equals(r.httpMethod) && !r.httpMethod.equalsIgnoreCase(m)) continue;
            if (pathMatcher.match(r.urlPattern, normalizedPath)) {
                matches.add(r);
            }
        }
        if (matches.isEmpty()) return null;
        if (matches.size() == 1) return matches.get(0);

        Comparator<String> cmp = pathMatcher.getPatternComparator(normalizedPath);
        matches.sort((a, b) -> {
            int c = cmp.compare(a.urlPattern, b.urlPattern);
            return c != 0 ? c : Integer.compare(b.urlPattern.length(), a.urlPattern.length());
        });
        return matches.get(0);
    }

    public boolean isPublicEndpoint(String method, String normalizedPath) {
        EndpointRule rule = matchEndpoint(method, normalizedPath);
        return rule != null && (rule.isPublic || "PUBLIC".equalsIgnoreCase(rule.requiredAction));
    }

    /**
     * Evaluates direct-access (non-gateway) request strictly against the live DB snapshot.
     */
    public EvalResult evaluateDirect(String username, List<String> roles, String subRole,
                                     String ownerAgent, String method, String normalizedPath) {
        Snapshot snap = snapshot;
        EndpointRule rule = matchEndpoint(method, normalizedPath);
        String effectiveRole = resolveRoleCode(subRole, roles);
        boolean isSuperAdmin = "SUPER_ADMIN".equalsIgnoreCase(effectiveRole)
                || ((roles != null && (roles.contains("ROLE_ADMIN") || roles.contains("ADMIN")))
                && (!StringUtils.hasText(subRole) || "ADMIN".equalsIgnoreCase(subRole)));

        if (rule != null && (rule.isPublic || "PUBLIC".equalsIgnoreCase(rule.requiredAction))) {
            return EvalResult.allow("*");
        }

        if (rule == null) {
            if (!snap.loaded || !defaultDeny || isSuperAdmin) {
                return EvalResult.allow(isSuperAdmin ? "*" : "");
            }
            return EvalResult.deny(String.format("Endpoint [%s %s] chưa được cấu hình phân quyền trong DB.", method, normalizedPath));
        }

        if ("AUTHENTICATED".equalsIgnoreCase(rule.requiredAction)) {
            return EvalResult.allow(resolveLiveActionsCsv(snap, effectiveRole, ownerAgent, isSuperAdmin));
        }

        if (isSuperAdmin) {
            return EvalResult.allow("*");
        }

        if (!snap.loaded) {
            return EvalResult.deny("Hệ thống phân quyền chưa đồng bộ xong, vui lòng gọi qua API Gateway hoặc thử lại.");
        }

        // Check platform_role_configs
        PlatformRoleRule pRule = snap.platformRoles.get(effectiveRole);
        if (pRule != null) {
            if (pRule.permissions.contains("*")) return EvalResult.allow("*");
            for (String raw : rule.requiredAction.split(",")) {
                String candidate = raw.trim();
                if (candidate.isEmpty()) continue;
                if (pRule.permissions.contains(candidate)) {
                    return EvalResult.allow(String.join(",", pRule.permissions));
                }
                int idx = candidate.indexOf('_');
                if (idx > 0 && pRule.permissions.contains(candidate.substring(0, idx) + "_FULL")) {
                    return EvalResult.allow(String.join(",", pRule.permissions));
                }
            }
            return EvalResult.deny(String.format("Tài khoản [%s] không có quyền [%s].", username, rule.requiredAction));
        }

        // Check agent_role_configs
        String ownerKey = StringUtils.hasText(ownerAgent) ? ownerAgent.trim().toLowerCase() : "default";
        AgentRoleRule aRule = snap.agentRoles.get(ownerKey + "::" + effectiveRole);
        if (aRule == null) {
            aRule = snap.agentRoles.get("default::" + effectiveRole);
        }
        if (aRule != null) {
            for (String raw : rule.requiredAction.split(",")) {
                String candidate = raw.trim();
                if (candidate.isEmpty()) continue;
                boolean hasAction = aRule.allowedActions.contains("*") || aRule.allowedActions.contains(candidate);
                if (!hasAction) continue;
                String mod = StringUtils.hasText(rule.requiredModule) ? rule.requiredModule : snap.actionModuleMap.get(candidate);
                if (StringUtils.hasText(mod) && !aRule.allowedModules.contains("*") && !aRule.allowedModules.contains(mod)) {
                    continue;
                }
                return EvalResult.allow(String.join(",", aRule.allowedActions));
            }
        }

        return EvalResult.deny(String.format("Tài khoản [%s] (vai trò: %s) không có quyền [%s].",
                username, effectiveRole, rule.requiredAction));
    }

    private String resolveLiveActionsCsv(Snapshot snap, String roleCode, String ownerAgent, boolean isSuperAdmin) {
        if (isSuperAdmin) return "*";
        if (!snap.loaded) return "";
        PlatformRoleRule pRule = snap.platformRoles.get(roleCode);
        if (pRule != null) return String.join(",", pRule.permissions);
        String ownerKey = StringUtils.hasText(ownerAgent) ? ownerAgent.trim().toLowerCase() : "default";
        AgentRoleRule aRule = snap.agentRoles.getOrDefault(ownerKey + "::" + roleCode, snap.agentRoles.get("default::" + roleCode));
        if (aRule == null) return "";
        return aRule.allowedActions.stream()
                .filter(act -> {
                    String mod = snap.actionModuleMap.get(act);
                    return mod == null || aRule.allowedModules.contains("*") || aRule.allowedModules.contains(mod);
                })
                .collect(Collectors.joining(","));
    }

    private String resolveRoleCode(String subRole, List<String> roles) {
        if (StringUtils.hasText(subRole)) {
            String clean = subRole.trim().toUpperCase();
            return clean.startsWith("ROLE_") ? clean.substring(5) : clean;
        }
        if (roles != null && !roles.isEmpty()) {
            String clean = roles.get(0).trim().toUpperCase();
            return clean.startsWith("ROLE_") ? clean.substring(5) : clean;
        }
        return "USER";
    }

    public static class EvalResult {
        public final boolean allowed;
        public final String effectiveActions;
        public final String message;

        private EvalResult(boolean allowed, String effectiveActions, String message) {
            this.allowed = allowed;
            this.effectiveActions = effectiveActions;
            this.message = message;
        }

        public static EvalResult allow(String actions) {
            return new EvalResult(true, actions, null);
        }

        public static EvalResult deny(String message) {
            return new EvalResult(false, "", message);
        }
    }

    public static class EndpointRule {
        public final String httpMethod;
        public final String urlPattern;
        public final String requiredAction;
        public final String requiredModule;
        public final boolean isPublic;

        public EndpointRule(String httpMethod, String urlPattern, String requiredAction,
                            String requiredModule, boolean isPublic) {
            this.httpMethod = httpMethod != null ? httpMethod.trim().toUpperCase() : "GET";
            this.urlPattern = urlPattern != null ? urlPattern.trim() : "/";
            this.requiredAction = requiredAction != null ? requiredAction.trim() : "AUTHENTICATED";
            this.requiredModule = requiredModule;
            this.isPublic = isPublic;
        }
    }

    public static class AgentRoleRule {
        public final Set<String> allowedModules;
        public final Set<String> allowedActions;

        public AgentRoleRule(Set<String> allowedModules, Set<String> allowedActions) {
            this.allowedModules = allowedModules;
            this.allowedActions = allowedActions;
        }
    }

    public static class PlatformRoleRule {
        public final Set<String> permissions;

        public PlatformRoleRule(Set<String> permissions) {
            this.permissions = permissions;
        }
    }

    public static class Snapshot {
        public final long version;
        public final boolean loaded;
        public final List<EndpointRule> endpoints;
        public final Map<String, AgentRoleRule> agentRoles;
        public final Map<String, PlatformRoleRule> platformRoles;
        public final Map<String, String> actionModuleMap;

        private Snapshot(long version, boolean loaded, List<EndpointRule> endpoints,
                         Map<String, AgentRoleRule> agentRoles, Map<String, PlatformRoleRule> platformRoles,
                         Map<String, String> actionModuleMap) {
            this.version = version;
            this.loaded = loaded;
            this.endpoints = endpoints;
            this.agentRoles = agentRoles;
            this.platformRoles = platformRoles;
            this.actionModuleMap = actionModuleMap;
        }

        public static Snapshot empty() {
            return new Snapshot(0L, false, Collections.emptyList(),
                    Collections.emptyMap(), Collections.emptyMap(), Collections.emptyMap());
        }

        public static Snapshot fromPayload(SnapshotPayload payload) {
            List<EndpointRule> eps = new ArrayList<>();
            if (payload.getEndpoints() != null) {
                for (EndpointPayload e : payload.getEndpoints()) {
                    if (StringUtils.hasText(e.getHttpMethod()) && StringUtils.hasText(e.getUrlPattern())) {
                        eps.add(new EndpointRule(e.getHttpMethod(), e.getUrlPattern(), e.getRequiredAction(),
                                e.getRequiredModule(), Boolean.TRUE.equals(e.getIsPublic())));
                    }
                }
            }
            Map<String, AgentRoleRule> aRoles = new HashMap<>();
            if (payload.getAgentRoles() != null) {
                for (AgentRolePayload r : payload.getAgentRoles()) {
                    if (!StringUtils.hasText(r.getAgentUsername()) || !StringUtils.hasText(r.getRoleCode())) continue;
                    String key = r.getAgentUsername().trim().toLowerCase() + "::" + r.getRoleCode().trim().toUpperCase();
                    Set<String> mods = r.getAllowedModules() != null ? new HashSet<>(r.getAllowedModules()) : Collections.emptySet();
                    Set<String> acts = r.getAllowedActions() != null ? new HashSet<>(r.getAllowedActions()) : Collections.emptySet();
                    aRoles.put(key, new AgentRoleRule(mods, acts));
                }
            }
            Map<String, PlatformRoleRule> pRoles = new HashMap<>();
            if (payload.getPlatformRoles() != null) {
                for (PlatformRolePayload r : payload.getPlatformRoles()) {
                    if (!StringUtils.hasText(r.getRoleCode())) continue;
                    Set<String> perms = r.getPermissions() != null ? new HashSet<>(r.getPermissions()) : Collections.emptySet();
                    pRoles.put(r.getRoleCode().trim().toUpperCase(), new PlatformRoleRule(perms));
                }
            }
            Map<String, String> modMap = payload.getActionModuleMap() != null
                    ? Collections.unmodifiableMap(new HashMap<>(payload.getActionModuleMap()))
                    : Collections.emptyMap();
            return new Snapshot(payload.getVersion(), true,
                    Collections.unmodifiableList(eps), Collections.unmodifiableMap(aRoles),
                    Collections.unmodifiableMap(pRoles), modMap);
        }
    }

    @Data @NoArgsConstructor
    public static class SnapshotPayload {
        private long version;
        private List<EndpointPayload> endpoints;
        private List<AgentRolePayload> agentRoles;
        private List<PlatformRolePayload> platformRoles;
        private Map<String, String> actionModuleMap;
    }

    @Data @NoArgsConstructor
    public static class EndpointPayload {
        private String httpMethod;
        private String urlPattern;
        private String requiredAction;
        private String requiredModule;
        private Boolean isPublic;
    }

    @Data @NoArgsConstructor
    public static class AgentRolePayload {
        private String agentUsername;
        private String roleCode;
        private List<String> allowedModules;
        private List<String> allowedActions;
    }

    @Data @NoArgsConstructor
    public static class PlatformRolePayload {
        private String roleCode;
        private List<String> permissions;
    }
}
