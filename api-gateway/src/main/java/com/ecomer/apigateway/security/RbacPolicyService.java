package com.ecomer.apigateway.security;

import jakarta.annotation.PostConstruct;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.util.AntPathMatcher;
import org.springframework.util.StringUtils;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

import java.time.Duration;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 100% Real-Time DB-Driven RBAC Policy Engine for API Gateway.
 *
 * - Loads full RBAC snapshot from user-management-service:
 *     1. api_endpoint_permissions  (HTTP method + AntPath pattern -> requiredAction + requiredModule + isPublic)
 *     2. agent_role_configs        ((agentUsername, roleCode) -> allowedModules + allowedActions + dataScope)
 *     3. platform_role_configs     (roleCode -> permissions)
 *     4. actionModuleMap           (actionCode -> moduleCode for BR-05 enforcement)
 * - Uses atomic volatile snapshot swap (zero race conditions during refresh).
 * - Matches URLs using AntPathMatcher sorted by specificity (getPatternComparator).
 * - Evaluates LIVE role permissions from DB snapshot on every request (changes in DB take effect immediately,
 *   even with existing JWTs, zero re-login required).
 */
@Service
@EnableScheduling
@Slf4j
public class RbacPolicyService {

    @Value("${user-service.url:http://localhost:8081}")
    private String userServiceUrl;

    @Value("${rbac.default-deny:true}")
    private boolean defaultDeny;

    private final AntPathMatcher pathMatcher = new AntPathMatcher();
    private final WebClient webClient = WebClient.builder().build();

    private volatile RbacSnapshot currentSnapshot = RbacSnapshot.empty();

    @PostConstruct
    public void init() {
        refreshNow().subscribe(
                ok -> {
                    if (ok) {
                        log.info("[RBAC-POLICY] Initial DB snapshot loaded successfully");
                    } else {
                        log.warn("[RBAC-POLICY] Initial DB snapshot load deferred (will retry every 5s)");
                    }
                },
                err -> log.warn("[RBAC-POLICY] Initial load error: {}", err.getMessage())
        );
    }

    /** Fast retry while empty (handles startup order), otherwise periodic 30s safety refresh */
    @Scheduled(fixedDelay = 5_000)
    public void retryWhileEmpty() {
        if (!currentSnapshot.isLoaded()) {
            refreshNow().subscribe();
        }
    }

    @Scheduled(fixedDelay = 30_000, initialDelay = 30_000)
    public void scheduledRefresh() {
        refreshNow().subscribe();
    }

    public Mono<Boolean> refreshNow() {
        return webClient.get()
                .uri(userServiceUrl + "/api/v1/permissions/rbac-snapshot")
                .retrieve()
                .bodyToMono(RbacSnapshotPayload.class)
                .timeout(Duration.ofSeconds(4))
                .map(payload -> {
                    if (payload == null || payload.getEndpoints() == null) {
                        return false;
                    }
                    RbacSnapshot next = RbacSnapshot.fromPayload(payload);
                    this.currentSnapshot = next;
                    log.info("[RBAC-POLICY] Synced DB snapshot v{}: {} endpoints, {} agentRoles, {} platformRoles",
                            next.version, next.endpoints.size(), next.agentRoles.size(), next.platformRoles.size());
                    return true;
                })
                .onErrorResume(ex -> {
                    log.warn("[RBAC-POLICY] Could not fetch rbac-snapshot from {}: {}", userServiceUrl, ex.getMessage());
                    return Mono.just(false);
                });
    }

    public RbacSnapshot getSnapshot() {
        return currentSnapshot;
    }

    public String normalizePath(String path) {
        if (path == null || path.isEmpty()) return "/";
        String p = path;
        if (p.startsWith("/api/v1/")) {
            p = p.substring(7);
        } else if (p.equals("/api/v1")) {
            p = "/";
        }
        int qIdx = p.indexOf('?');
        if (qIdx >= 0) p = p.substring(0, qIdx);
        if (p.endsWith("/") && p.length() > 1) {
            p = p.substring(0, p.length() - 1);
        }
        return p;
    }

    /**
     * Find the MOST SPECIFIC matching EndpointRule using AntPathMatcher.
     */
    public EndpointRule matchEndpoint(String method, String normalizedPath) {
        RbacSnapshot snap = currentSnapshot;
        if (!snap.isLoaded() || snap.endpoints.isEmpty()) {
            return null;
        }
        String m = method != null ? method.toUpperCase() : "GET";

        List<EndpointRule> matches = new ArrayList<>();
        for (EndpointRule rule : snap.endpoints) {
            if (!"*".equals(rule.httpMethod) && !rule.httpMethod.equalsIgnoreCase(m)) {
                continue;
            }
            if (pathMatcher.match(rule.urlPattern, normalizedPath)) {
                matches.add(rule);
            }
        }

        if (matches.isEmpty()) {
            return null;
        }
        if (matches.size() == 1) {
            return matches.get(0);
        }

        Comparator<String> comparator = pathMatcher.getPatternComparator(normalizedPath);
        matches.sort((a, b) -> {
            // Exact HTTP method beats wildcard "*"
            boolean aWild = "*".equals(a.httpMethod);
            boolean bWild = "*".equals(b.httpMethod);
            if (aWild != bWild) return aWild ? 1 : -1;
            int cmp = comparator.compare(a.urlPattern, b.urlPattern);
            if (cmp != 0) return cmp;
            return Integer.compare(b.urlPattern.length(), a.urlPattern.length());
        });
        return matches.get(0);
    }

    public boolean isPublicEndpoint(String method, String normalizedPath) {
        EndpointRule rule = matchEndpoint(method, normalizedPath);
        return rule != null && (rule.isPublic || "PUBLIC".equalsIgnoreCase(rule.requiredAction));
    }

    /**
     * Evaluate live DB-driven RBAC decision for an authenticated user.
     */
    public AccessDecision evaluateAccess(UserIdentity user, String method, String normalizedPath) {
        RbacSnapshot snap = currentSnapshot;
        EndpointRule rule = matchEndpoint(method, normalizedPath);

        // Resolve user's live effective role policy from DB snapshot
        EffectiveRolePolicy policy = resolveLivePolicy(snap, user);

        // 1. Public endpoint
        if (rule != null && (rule.isPublic || "PUBLIC".equalsIgnoreCase(rule.requiredAction))) {
            return AccessDecision.allow(policy, "PUBLIC");
        }

        // 2. Endpoint not registered in api_endpoint_permissions
        if (rule == null) {
            if (!snap.isLoaded()) {
                // Snapshot hasn't loaded yet — degrade gracefully using JWT fallback for authenticated users
                return AccessDecision.allow(policy, "SNAPSHOT_PENDING");
            }
            if (!defaultDeny || policy.isPlatformSuperAdmin) {
                return AccessDecision.allow(policy, policy.isPlatformSuperAdmin ? "SUPER_ADMIN_BYPASS" : "UNMAPPED_ALLOW");
            }
            return AccessDecision.deny(policy, "UNREGISTERED_ENDPOINT",
                    String.format("Endpoint [%s %s] chưa được cấu hình phân quyền trong bảng api_endpoint_permissions.", method, normalizedPath));
        }

        // 3. Authenticated-only endpoint (any valid logged-in user)
        if ("AUTHENTICATED".equalsIgnoreCase(rule.requiredAction)) {
            return AccessDecision.allow(policy, "AUTHENTICATED");
        }

        // 4. Platform SUPER_ADMIN wildcard
        if (policy.isPlatformSuperAdmin || policy.effectiveActions.contains("*")) {
            return AccessDecision.allow(policy, rule.requiredAction);
        }

        // 5. Evaluate candidate actions (comma-separated OR list)
        String[] requiredCandidates = rule.requiredAction.split(",");
        for (String rawCandidate : requiredCandidates) {
            String candidate = rawCandidate.trim();
            if (candidate.isEmpty()) continue;

            if (policy.matchesAction(candidate, rule.requiredModule, snap.actionModuleMap)) {
                return AccessDecision.allow(policy, candidate);
            }
        }

        String msg = String.format(
                "Tài khoản [%s] (vai trò: %s) không có quyền [%s] để truy cập [%s %s]. Liên hệ Quản trị viên để được cấp quyền.",
                user.username, user.effectiveRoleCode(), rule.requiredAction, method, normalizedPath);
        return AccessDecision.deny(policy, rule.requiredAction, msg);
    }

    private EffectiveRolePolicy resolveLivePolicy(RbacSnapshot snap, UserIdentity user) {
        String roleCode = user.effectiveRoleCode();
        boolean isPlatformSuperAdmin = isSuperAdminIdentity(user, roleCode);

        // Platform SUPER_ADMIN -> full wildcard
        if (isPlatformSuperAdmin) {
            return EffectiveRolePolicy.superAdmin();
        }

        // If snapshot not loaded yet, fallback to JWT claims
        if (!snap.isLoaded()) {
            Set<String> jwtActions = splitToSet(user.jwtAllowedActions);
            Set<String> jwtModules = splitToSet(user.jwtAllowedModules);
            return new EffectiveRolePolicy(false, false, jwtActions, jwtModules, "ALL_PROPERTIES");
        }

        // 1. Check platform_role_configs first (SUPER_ADMIN, FINANCE_ADMIN, CONTENT_ADMIN, USER, PENDING_AGENT, etc.)
        PlatformRoleRule platformRole = snap.platformRoles.get(roleCode);
        if (platformRole != null) {
            boolean wildcard = platformRole.permissions.contains("*");
            return new EffectiveRolePolicy(
                    wildcard,
                    true,
                    platformRole.permissions,
                    Collections.emptySet(),
                    platformRole.scope != null ? platformRole.scope : "ALL"
            );
        }

        // 2. Check agent_role_configs: exact (ownerAgent, roleCode) -> fallback ("DEFAULT", roleCode)
        String ownerKey = StringUtils.hasText(user.ownerAgent) ? user.ownerAgent.trim().toLowerCase() : "default";
        AgentRoleRule agentRole = snap.agentRoles.get(ownerKey + "::" + roleCode);
        if (agentRole == null) {
            agentRole = snap.agentRoles.get("default::" + roleCode);
        }

        if (agentRole != null) {
            // Compute effective actions with BR-05 (parent module must be enabled)
            Set<String> effectiveActions = new LinkedHashSet<>();
            for (String act : agentRole.allowedActions) {
                if ("*".equals(act)) {
                    effectiveActions.add("*");
                    continue;
                }
                String mod = snap.actionModuleMap.get(act);
                if (mod != null && !agentRole.allowedModules.contains(mod)) {
                    continue;
                }
                effectiveActions.add(act);
            }
            return new EffectiveRolePolicy(
                    false,
                    false,
                    effectiveActions,
                    agentRole.allowedModules,
                    agentRole.dataScope != null ? agentRole.dataScope : "ASSIGNED_PROPERTY"
            );
        }

        // 3. Unknown role not found in DB -> empty permissions (fail-closed)
        return new EffectiveRolePolicy(false, false, Collections.emptySet(), Collections.emptySet(), "PERSONAL");
    }

    private boolean isSuperAdminIdentity(UserIdentity user, String roleCode) {
        if ("SUPER_ADMIN".equalsIgnoreCase(roleCode)) {
            return true;
        }
        // Only treat base ROLE_ADMIN as SUPER_ADMIN if no specific restricted platform subRole is set
        boolean hasAdminRole = user.roles != null && (user.roles.contains("ROLE_ADMIN") || user.roles.contains("ADMIN"));
        return hasAdminRole && (!StringUtils.hasText(user.subRole) || "ADMIN".equalsIgnoreCase(user.subRole));
    }

    private static Set<String> splitToSet(String csv) {
        if (!StringUtils.hasText(csv)) return Collections.emptySet();
        return Arrays.stream(csv.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toCollection(LinkedHashSet::new));
    }

    // =========================================================================
    // Immutable Data Structures
    // =========================================================================

    public static class UserIdentity {
        public final String username;
        public final String userId;
        public final List<String> roles;
        public final String subRole;
        public final String ownerAgent;
        public final String jwtAllowedActions;
        public final String jwtAllowedModules;

        public UserIdentity(String username, String userId, List<String> roles, String subRole,
                            String ownerAgent, String jwtAllowedActions, String jwtAllowedModules) {
            this.username = username;
            this.userId = userId;
            this.roles = roles != null ? roles : Collections.emptyList();
            this.subRole = subRole;
            this.ownerAgent = ownerAgent;
            this.jwtAllowedActions = jwtAllowedActions;
            this.jwtAllowedModules = jwtAllowedModules;
        }

        public String effectiveRoleCode() {
            if (StringUtils.hasText(subRole)) {
                String clean = subRole.trim().toUpperCase();
                return clean.startsWith("ROLE_") ? clean.substring(5) : clean;
            }
            if (roles != null) {
                for (String r : roles) {
                    if (StringUtils.hasText(r)) {
                        String clean = r.trim().toUpperCase();
                        return clean.startsWith("ROLE_") ? clean.substring(5) : clean;
                    }
                }
            }
            return "USER";
        }
    }

    public static class EffectiveRolePolicy {
        public final boolean isPlatformSuperAdmin;
        public final boolean isPlatformRole;
        public final Set<String> effectiveActions;
        public final Set<String> allowedModules;
        public final String dataScope;

        public EffectiveRolePolicy(boolean isPlatformSuperAdmin, boolean isPlatformRole,
                                   Set<String> effectiveActions, Set<String> allowedModules, String dataScope) {
            this.isPlatformSuperAdmin = isPlatformSuperAdmin;
            this.isPlatformRole = isPlatformRole;
            this.effectiveActions = effectiveActions != null ? effectiveActions : Collections.emptySet();
            this.allowedModules = allowedModules != null ? allowedModules : Collections.emptySet();
            this.dataScope = dataScope != null ? dataScope : "ASSIGNED_PROPERTY";
        }

        public static EffectiveRolePolicy superAdmin() {
            return new EffectiveRolePolicy(true, true, Set.of("*"), Set.of("*"), "ALL");
        }

        public boolean matchesAction(String requiredAction, String explicitModule, Map<String, String> actionModuleMap) {
            if (effectiveActions.contains("*")) return true;

            // Exact match
            boolean hasAction = effectiveActions.contains(requiredAction);

            // Platform-level *_FULL wildcard (e.g., BOOKING_FULL satisfies BOOKING_VIEW, BOOKING_CREATE...)
            if (!hasAction && isPlatformRole) {
                int idx = requiredAction.indexOf('_');
                if (idx > 0) {
                    String prefix = requiredAction.substring(0, idx);
                    if (effectiveActions.contains(prefix + "_FULL")) {
                        hasAction = true;
                    }
                }
            }

            if (!hasAction) return false;

            // For agent/host roles, enforce module check (BR-05)
            if (!isPlatformRole) {
                String moduleToCheck = StringUtils.hasText(explicitModule)
                        ? explicitModule
                        : actionModuleMap.get(requiredAction);
                if (StringUtils.hasText(moduleToCheck) && !allowedModules.contains("*") && !allowedModules.contains(moduleToCheck)) {
                    return false;
                }
            }

            return true;
        }

        public String actionsCsv() {
            return isPlatformSuperAdmin ? "*" : String.join(",", effectiveActions);
        }

        public String modulesCsv() {
            return isPlatformSuperAdmin ? "*" : String.join(",", allowedModules);
        }
    }

    public static class AccessDecision {
        public final boolean allowed;
        public final EffectiveRolePolicy policy;
        public final String matchedAction;
        public final String denyMessage;

        private AccessDecision(boolean allowed, EffectiveRolePolicy policy, String matchedAction, String denyMessage) {
            this.allowed = allowed;
            this.policy = policy;
            this.matchedAction = matchedAction;
            this.denyMessage = denyMessage;
        }

        public static AccessDecision allow(EffectiveRolePolicy policy, String matchedAction) {
            return new AccessDecision(true, policy, matchedAction, null);
        }

        public static AccessDecision deny(EffectiveRolePolicy policy, String requiredAction, String denyMessage) {
            return new AccessDecision(false, policy, requiredAction, denyMessage);
        }
    }

    public static class EndpointRule {
        public final String httpMethod;
        public final String urlPattern;
        public final String requiredAction;
        public final String requiredModule;
        public final String serviceName;
        public final boolean isPublic;

        public EndpointRule(String httpMethod, String urlPattern, String requiredAction,
                            String requiredModule, String serviceName, boolean isPublic) {
            this.httpMethod = httpMethod != null ? httpMethod.trim().toUpperCase() : "GET";
            this.urlPattern = urlPattern != null ? urlPattern.trim() : "/";
            this.requiredAction = requiredAction != null ? requiredAction.trim() : "AUTHENTICATED";
            this.requiredModule = requiredModule;
            this.serviceName = serviceName;
            this.isPublic = isPublic;
        }
    }

    public static class AgentRoleRule {
        public final String agentUsername;
        public final String roleCode;
        public final String dataScope;
        public final Set<String> allowedModules;
        public final Set<String> allowedActions;

        public AgentRoleRule(String agentUsername, String roleCode, String dataScope,
                             Set<String> allowedModules, Set<String> allowedActions) {
            this.agentUsername = agentUsername;
            this.roleCode = roleCode;
            this.dataScope = dataScope;
            this.allowedModules = allowedModules;
            this.allowedActions = allowedActions;
        }
    }

    public static class PlatformRoleRule {
        public final String roleCode;
        public final String category;
        public final String scope;
        public final Set<String> permissions;

        public PlatformRoleRule(String roleCode, String category, String scope, Set<String> permissions) {
            this.roleCode = roleCode;
            this.category = category;
            this.scope = scope;
            this.permissions = permissions;
        }
    }

    public static class RbacSnapshot {
        public final long version;
        public final boolean loaded;
        public final List<EndpointRule> endpoints;
        public final Map<String, AgentRoleRule> agentRoles;       // key: lower(agentUsername) + "::" + UPPER(roleCode)
        public final Map<String, PlatformRoleRule> platformRoles; // key: UPPER(roleCode)
        public final Map<String, String> actionModuleMap;

        private RbacSnapshot(long version, boolean loaded, List<EndpointRule> endpoints,
                             Map<String, AgentRoleRule> agentRoles,
                             Map<String, PlatformRoleRule> platformRoles,
                             Map<String, String> actionModuleMap) {
            this.version = version;
            this.loaded = loaded;
            this.endpoints = endpoints;
            this.agentRoles = agentRoles;
            this.platformRoles = platformRoles;
            this.actionModuleMap = actionModuleMap;
        }

        public boolean isLoaded() {
            return loaded;
        }

        public static RbacSnapshot empty() {
            return new RbacSnapshot(0L, false, Collections.emptyList(),
                    Collections.emptyMap(), Collections.emptyMap(), Collections.emptyMap());
        }

        public static RbacSnapshot fromPayload(RbacSnapshotPayload payload) {
            List<EndpointRule> eps = new ArrayList<>();
            if (payload.getEndpoints() != null) {
                for (EndpointPayload e : payload.getEndpoints()) {
                    if (StringUtils.hasText(e.getHttpMethod()) && StringUtils.hasText(e.getUrlPattern())) {
                        eps.add(new EndpointRule(
                                e.getHttpMethod(),
                                e.getUrlPattern(),
                                e.getRequiredAction(),
                                e.getRequiredModule(),
                                e.getServiceName(),
                                Boolean.TRUE.equals(e.getIsPublic())
                        ));
                    }
                }
            }

            Map<String, AgentRoleRule> aRoles = new HashMap<>();
            if (payload.getAgentRoles() != null) {
                for (AgentRolePayload r : payload.getAgentRoles()) {
                    if (!StringUtils.hasText(r.getAgentUsername()) || !StringUtils.hasText(r.getRoleCode())) continue;
                    String key = r.getAgentUsername().trim().toLowerCase() + "::" + r.getRoleCode().trim().toUpperCase();
                    Set<String> mods = r.getAllowedModules() != null
                            ? r.getAllowedModules().stream().filter(StringUtils::hasText).map(String::trim).collect(Collectors.toSet())
                            : Collections.emptySet();
                    Set<String> acts = r.getAllowedActions() != null
                            ? r.getAllowedActions().stream().filter(StringUtils::hasText).map(String::trim).collect(Collectors.toSet())
                            : Collections.emptySet();
                    aRoles.put(key, new AgentRoleRule(r.getAgentUsername(), r.getRoleCode().trim().toUpperCase(), r.getDataScope(), mods, acts));
                }
            }

            Map<String, PlatformRoleRule> pRoles = new HashMap<>();
            if (payload.getPlatformRoles() != null) {
                for (PlatformRolePayload r : payload.getPlatformRoles()) {
                    if (!StringUtils.hasText(r.getRoleCode())) continue;
                    String code = r.getRoleCode().trim().toUpperCase();
                    Set<String> perms = r.getPermissions() != null
                            ? r.getPermissions().stream().filter(StringUtils::hasText).map(String::trim).collect(Collectors.toSet())
                            : Collections.emptySet();
                    pRoles.put(code, new PlatformRoleRule(code, r.getCategory(), r.getScope(), perms));
                }
            }

            Map<String, String> modMap = payload.getActionModuleMap() != null
                    ? Collections.unmodifiableMap(new HashMap<>(payload.getActionModuleMap()))
                    : Collections.emptyMap();

            return new RbacSnapshot(
                    payload.getVersion(),
                    true,
                    Collections.unmodifiableList(eps),
                    Collections.unmodifiableMap(aRoles),
                    Collections.unmodifiableMap(pRoles),
                    modMap
            );
        }
    }

    // =========================================================================
    // JSON Deserialization DTOs
    // =========================================================================

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class RbacSnapshotPayload {
        private long version;
        private List<EndpointPayload> endpoints;
        private List<AgentRolePayload> agentRoles;
        private List<PlatformRolePayload> platformRoles;
        private Map<String, String> actionModuleMap;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class EndpointPayload {
        private Long id;
        private String httpMethod;
        private String urlPattern;
        private String requiredAction;
        private String requiredModule;
        private String serviceName;
        private Boolean isPublic;
        private String description;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AgentRolePayload {
        private String agentUsername;
        private String roleCode;
        private String dataScope;
        private List<String> allowedModules;
        private List<String> allowedActions;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PlatformRolePayload {
        private String roleCode;
        private String category;
        private String scope;
        private List<String> permissions;
    }
}
