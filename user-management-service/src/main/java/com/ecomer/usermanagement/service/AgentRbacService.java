package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.AgentRoleConfigDTO;
import com.ecomer.usermanagement.entity.AgentRoleConfig;
import com.ecomer.usermanagement.entity.PlatformRoleConfig;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.repository.AgentRoleConfigRepository;
import com.ecomer.usermanagement.repository.PlatformRoleConfigRepository;
import com.ecomer.usermanagement.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(rollbackFor = Throwable.class)
public class AgentRbacService {

    private static final Map<String, String> ACTION_MODULE_MAP = new LinkedHashMap<>();

    static {
        // 1. HOST_ROOM_TYPES
        ACTION_MODULE_MAP.put("ROOM_TYPE_VIEW", "HOST_ROOM_TYPES");
        ACTION_MODULE_MAP.put("ROOM_TYPE_CREATE", "HOST_ROOM_TYPES");
        ACTION_MODULE_MAP.put("ROOM_TYPE_EDIT", "HOST_ROOM_TYPES");
        ACTION_MODULE_MAP.put("ROOM_TYPE_DELETE", "HOST_ROOM_TYPES");

        // 2. HOST_ROOMS
        ACTION_MODULE_MAP.put("ROOM_VIEW", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("ROOM_CREATE", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("ROOM_EDIT", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("ROOM_STATUS_CHANGE", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("ROOM_DELETE", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("ROOM_IMPORT_EXCEL", "HOST_ROOMS");
        ACTION_MODULE_MAP.put("AMENITY_MANAGE", "HOST_ROOMS");

        // 3. HOST_MARKETPLACE
        ACTION_MODULE_MAP.put("MARKETPLACE_VIEW", "HOST_MARKETPLACE");
        ACTION_MODULE_MAP.put("ROOM_MARKETPLACE_POST", "HOST_MARKETPLACE");
        ACTION_MODULE_MAP.put("MARKETPLACE_EDIT", "HOST_MARKETPLACE");
        ACTION_MODULE_MAP.put("MARKETPLACE_DELETE", "HOST_MARKETPLACE");

        // 4. HOST_BOOKINGS
        ACTION_MODULE_MAP.put("BOOKING_VIEW", "HOST_BOOKINGS");
        ACTION_MODULE_MAP.put("BOOKING_CREATE", "HOST_BOOKINGS");
        ACTION_MODULE_MAP.put("BOOKING_EDIT", "HOST_BOOKINGS");
        ACTION_MODULE_MAP.put("BOOKING_CHECKIN", "HOST_BOOKINGS");
        ACTION_MODULE_MAP.put("BOOKING_CHECKOUT", "HOST_BOOKINGS");
        ACTION_MODULE_MAP.put("BOOKING_CANCEL", "HOST_BOOKINGS");

        // 5. HOST_CUSTOMERS
        ACTION_MODULE_MAP.put("CUSTOMER_VIEW", "HOST_CUSTOMERS");
        ACTION_MODULE_MAP.put("CUSTOMER_CREATE", "HOST_CUSTOMERS");
        ACTION_MODULE_MAP.put("CUSTOMER_EDIT", "HOST_CUSTOMERS");
        ACTION_MODULE_MAP.put("CUSTOMER_POLICE", "HOST_CUSTOMERS");
        ACTION_MODULE_MAP.put("CUSTOMER_DELETE", "HOST_CUSTOMERS");

        // 6. HOST_SERVICES
        ACTION_MODULE_MAP.put("SERVICE_VIEW", "HOST_SERVICES");
        ACTION_MODULE_MAP.put("SERVICE_ORDER_CREATE", "HOST_SERVICES");
        ACTION_MODULE_MAP.put("SERVICE_ITEM_CREATE", "HOST_SERVICES");
        ACTION_MODULE_MAP.put("SERVICE_ITEM_EDIT", "HOST_SERVICES");
        ACTION_MODULE_MAP.put("SERVICE_ITEM_DELETE", "HOST_SERVICES");

        // 7. HOST_HOUSEKEEPING
        ACTION_MODULE_MAP.put("HOUSEKEEPING_VIEW", "HOST_HOUSEKEEPING");
        ACTION_MODULE_MAP.put("HOUSEKEEPING_DONE", "HOST_HOUSEKEEPING");
        ACTION_MODULE_MAP.put("HOUSEKEEPING_HISTORY_VIEW", "HOST_HOUSEKEEPING");
        ACTION_MODULE_MAP.put("HOUSEKEEPING_RECLEAN", "HOST_HOUSEKEEPING");
        ACTION_MODULE_MAP.put("MAINTENANCE_CREATE", "HOST_HOUSEKEEPING");
        ACTION_MODULE_MAP.put("MAINTENANCE_RESOLVE", "HOST_HOUSEKEEPING");

        // 8. HOST_LEASES
        ACTION_MODULE_MAP.put("LEASE_VIEW", "HOST_LEASES");
        ACTION_MODULE_MAP.put("LEASE_CREATE", "HOST_LEASES");
        ACTION_MODULE_MAP.put("LEASE_SIGN_ELECTRONIC", "HOST_LEASES");
        ACTION_MODULE_MAP.put("LEASE_DELETE", "HOST_LEASES");

        // 9. HOST_LEDGER
        ACTION_MODULE_MAP.put("FINANCE_VIEW", "HOST_LEDGER");
        ACTION_MODULE_MAP.put("FINANCE_RECEIPT_CREATE", "HOST_LEDGER");
        ACTION_MODULE_MAP.put("FINANCE_PAYMENT_CREATE", "HOST_LEDGER");
        ACTION_MODULE_MAP.put("FINANCE_PAYOUT_REQUEST", "HOST_LEDGER");
        ACTION_MODULE_MAP.put("FINANCE_DELETE", "HOST_LEDGER");

        // 10. HOST_PRICING
        ACTION_MODULE_MAP.put("PRICING_VIEW", "HOST_PRICING");
        ACTION_MODULE_MAP.put("PRICING_VOUCHER_CREATE", "HOST_PRICING");
        ACTION_MODULE_MAP.put("PRICING_RULE_UPDATE", "HOST_PRICING");
        ACTION_MODULE_MAP.put("PRICING_VOUCHER_DELETE", "HOST_PRICING");

        // 11. HOST_STAFF_MANAGEMENT
        ACTION_MODULE_MAP.put("STAFF_VIEW", "HOST_STAFF_MANAGEMENT");
        ACTION_MODULE_MAP.put("STAFF_CREATE", "HOST_STAFF_MANAGEMENT");
        ACTION_MODULE_MAP.put("STAFF_EDIT", "HOST_STAFF_MANAGEMENT");
        ACTION_MODULE_MAP.put("STAFF_LOCK", "HOST_STAFF_MANAGEMENT");
        ACTION_MODULE_MAP.put("STAFF_DELETE", "HOST_STAFF_MANAGEMENT");

        // 12. HOST_DASHBOARD_ANALYTICS
        ACTION_MODULE_MAP.put("ANALYTICS_VIEW", "HOST_DASHBOARD_ANALYTICS");
        ACTION_MODULE_MAP.put("ANALYTICS_EXPORT", "HOST_DASHBOARD_ANALYTICS");

        // 13. HOST_REVIEWS (Đánh giá & Phản hồi khách hàng)
        ACTION_MODULE_MAP.put("REVIEW_VIEW", "HOST_REVIEWS");
        ACTION_MODULE_MAP.put("REVIEW_REPLY", "HOST_REVIEWS");

        // 14. HOST_AUTOMATION (Auto-Job & Lịch sử quét tự động)
        ACTION_MODULE_MAP.put("AUTO_JOB_VIEW", "HOST_AUTOMATION");
        ACTION_MODULE_MAP.put("AUTO_JOB_RUN", "HOST_AUTOMATION");

        // 15. HOST_BLOG (Tin tức & Bài báo PR trả phí)
        ACTION_MODULE_MAP.put("HOST_BLOG_VIEW", "HOST_BLOG");
        ACTION_MODULE_MAP.put("HOST_BLOG_CREATE", "HOST_BLOG");
        ACTION_MODULE_MAP.put("HOST_BLOG_PAY", "HOST_BLOG");
        ACTION_MODULE_MAP.put("HOST_BLOG_DELETE", "HOST_BLOG");
    }

    private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger(AgentRbacService.class);

    private final AgentRoleConfigRepository rbacRepository;
    private final PlatformRoleConfigRepository platformRoleConfigRepository;
    private final UserRepository userRepository;
    private final RbacCacheSyncPublisher syncPublisher;

    public Map<String, String> getActionModuleMap() {
        return Collections.unmodifiableMap(ACTION_MODULE_MAP);
    }

    @Transactional(readOnly = true)
    public String resolveHostUsername(String agentUsername) {
        if (agentUsername == null || agentUsername.isBlank() || agentUsername.equalsIgnoreCase("DEFAULT")) {
            return "DEFAULT";
        }
        return userRepository.findByUsername(agentUsername)
                .map(user -> {
                    if (user.getParentAgentId() != null) {
                        return userRepository.findById(user.getParentAgentId())
                                .map(User::getUsername)
                                .orElse(user.getUsername());
                    }
                    return user.getUsername();
                })
                .orElse(agentUsername);
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<AgentRoleConfigDTO> getRolesForAgent(String agentUsername) {
        String effectiveAgent = resolveHostUsername(agentUsername);
        List<AgentRoleConfig> roles = rbacRepository.findByAgentUsernameOrderByCreatedAtAsc(effectiveAgent);

        if (roles.isEmpty()) {
            log.info("No RBAC roles configured for agent [{}], seeding standard default matrix...", effectiveAgent);
            return resetToDefaults(effectiveAgent);
        }

        return roles.stream()
                .map(AgentRoleConfigDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Resolve effective DB-backed actions for a user, strictly enforcing BR-05 (parent module must be allowed).
     */
    @Transactional(readOnly = true)
    public Set<String> resolveEffectiveActions(String username, String subRole) {
        if (subRole == null || subRole.isBlank()) {
            return Collections.emptySet();
        }
        String normalizedRole = subRole.trim().toUpperCase();

        // 1. Check platform_role_configs first (SUPER_ADMIN, FINANCE_ADMIN, USER, PENDING_AGENT, etc.)
        Optional<PlatformRoleConfig> platformOpt = platformRoleConfigRepository.findByRoleCodeIgnoreCase(normalizedRole);
        if (platformOpt.isPresent()) {
            String perms = platformOpt.get().getPermissions();
            if (perms == null || perms.isBlank()) {
                return Collections.emptySet();
            }
            return Arrays.stream(perms.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .collect(Collectors.toCollection(LinkedHashSet::new));
        }

        // 2. Check agent_role_configs under owner agent (with fallback to DEFAULT)
        String effectiveAgent = resolveHostUsername(username);
        Optional<AgentRoleConfig> roleOpt = rbacRepository.findByAgentUsernameAndRoleCode(effectiveAgent, normalizedRole)
                .or(() -> rbacRepository.findByAgentUsernameAndRoleCode("DEFAULT", normalizedRole));

        if (roleOpt.isEmpty()) {
            return Collections.emptySet();
        }

        return extractEffectiveActions(roleOpt.get());
    }

    @Transactional(readOnly = true)
    public Set<String> resolveEffectiveModules(String username, String subRole) {
        if (subRole == null || subRole.isBlank()) {
            return Collections.emptySet();
        }
        String normalizedRole = subRole.trim().toUpperCase();
        String effectiveAgent = resolveHostUsername(username);
        Optional<AgentRoleConfig> roleOpt = rbacRepository.findByAgentUsernameAndRoleCode(effectiveAgent, normalizedRole)
                .or(() -> rbacRepository.findByAgentUsernameAndRoleCode("DEFAULT", normalizedRole));

        if (roleOpt.isEmpty() || roleOpt.get().getAllowedModules() == null) {
            return Collections.emptySet();
        }

        return Arrays.stream(roleOpt.get().getAllowedModules().split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .collect(Collectors.toCollection(LinkedHashSet::new));
    }

    public static Set<String> extractEffectiveActions(AgentRoleConfig role) {
        if (role == null || role.getAllowedActions() == null || role.getAllowedActions().isBlank()) {
            return Collections.emptySet();
        }

        Set<String> allowedModules = (role.getAllowedModules() != null && !role.getAllowedModules().isBlank())
                ? Arrays.stream(role.getAllowedModules().split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .collect(Collectors.toSet())
                : Collections.emptySet();

        Set<String> effective = new LinkedHashSet<>();
        for (String raw : role.getAllowedActions().split(",")) {
            String action = raw.trim();
            if (action.isEmpty()) continue;
            if ("*".equals(action)) {
                effective.add("*");
                continue;
            }
            // BR-05: If action belongs to a module, that module MUST be enabled
            String requiredModule = ACTION_MODULE_MAP.get(action);
            if (requiredModule != null && !allowedModules.contains(requiredModule)) {
                continue;
            }
            effective.add(action);
        }
        return effective;
    }

    /**
     * 100% DB-driven action check for a user (username + subRole + actionCode).
     */
    @Transactional(readOnly = true)
    public boolean isActionAllowedForUser(String username, String subRole, String actionCode) {
        if (actionCode == null || actionCode.isBlank()) {
            return false;
        }
        if ("SUPER_ADMIN".equalsIgnoreCase(subRole)) {
            return true;
        }

        Set<String> effectiveActions = resolveEffectiveActions(username, subRole);
        if (effectiveActions.contains("*")) {
            return true;
        }
        return effectiveActions.contains(actionCode.trim());
    }

    @Transactional(rollbackFor = Throwable.class)
    public AgentRoleConfigDTO saveOrUpdateRole(String agentUsername, AgentRoleConfigDTO dto) {
        String effectiveAgent = resolveHostUsername(agentUsername);
        String modulesJoined = (dto.getAllowedModules() != null)
                ? dto.getAllowedModules().stream().map(String::trim).filter(s -> !s.isEmpty()).collect(Collectors.joining(","))
                : "";
        String actionsJoined = (dto.getAllowedActions() != null)
                ? dto.getAllowedActions().stream().map(String::trim).filter(s -> !s.isEmpty()).collect(Collectors.joining(","))
                : "";

        AgentRoleConfig role = rbacRepository.findByAgentUsernameAndRoleCode(effectiveAgent, dto.getRoleCode())
                .orElse(AgentRoleConfig.builder()
                        .agentUsername(effectiveAgent)
                        .roleCode(dto.getRoleCode())
                        .build());

        role.setRoleName(dto.getRoleName());
        role.setDescription(dto.getDescription());
        role.setColor(dto.getColor() != null ? dto.getColor() : "#38bdf8");
        role.setIcon(dto.getIcon() != null ? dto.getIcon() : "fa-user-tag");
        role.setDataScope(dto.getDataScope() != null ? dto.getDataScope() : "ASSIGNED_PROPERTY");
        role.setAllowedModules(modulesJoined);
        role.setAllowedActions(actionsJoined);
        role.setIsCustom(dto.getIsCustom() != null ? dto.getIsCustom() : false);

        AgentRoleConfig saved = rbacRepository.save(role);
        syncPublisher.bumpVersionAndNotify("agent-role-saved:" + effectiveAgent + ":" + role.getRoleCode());
        log.info("Saved RBAC role [{}] with DataScope [{}] for agent [{}] with actions: [{}]",
                role.getRoleCode(), role.getDataScope(), effectiveAgent, actionsJoined);
        return AgentRoleConfigDTO.fromEntity(saved);
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteCustomRole(String agentUsername, String roleCode) {
        String effectiveAgent = resolveHostUsername(agentUsername);
        rbacRepository.deleteByAgentUsernameAndRoleCode(effectiveAgent, roleCode);
        syncPublisher.bumpVersionAndNotify("agent-role-deleted:" + effectiveAgent + ":" + roleCode);
        log.info("Deleted custom RBAC role [{}] for agent [{}]", roleCode, effectiveAgent);
    }

    @Transactional(rollbackFor = Throwable.class)
    public List<AgentRoleConfigDTO> resetToDefaults(String agentUsername) {
        String effectiveAgent = resolveHostUsername(agentUsername);

        List<AgentRoleConfig> defaults = new ArrayList<>();

        // 1. AGENT_ADMIN
        defaults.add(upsertDefault(effectiveAgent, "AGENT_ADMIN",
                "Agent Admin (Chủ Cơ Sở)",
                "Chủ sở hữu hoặc Giám đốc vận hành chuỗi lưu trú, toàn quyền 14 module, ký điện tử, quản lý nhân sự & tự động hóa",
                "#fbbf24", "fa-crown", "ALL_PROPERTIES",
                "HOST_DASHBOARD_ANALYTICS,HOST_ROOM_TYPES,HOST_ROOMS,HOST_STAFF_MANAGEMENT,HOST_MARKETPLACE,HOST_SERVICES,HOST_LEASES,HOST_HOUSEKEEPING,HOST_LEDGER,HOST_CUSTOMERS,HOST_PRICING,HOST_BOOKINGS,HOST_REVIEWS,HOST_AUTOMATION",
                "ANALYTICS_VIEW,ANALYTICS_EXPORT,ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,STAFF_VIEW,STAFF_CREATE,STAFF_EDIT,STAFF_LOCK,STAFF_DELETE,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,PRICING_RULE_UPDATE,PRICING_VOUCHER_DELETE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW,AUTO_JOB_RUN"));

        // 2. BOOKING_STAFF
        defaults.add(upsertDefault(effectiveAgent, "BOOKING_STAFF",
                "Booking Staff (Lễ Tân / Đặt Phòng)",
                "Phụ trách check-in/out, gán phòng, order dịch vụ ăn uống, lịch sử dọn phòng và CRM khách tạm trú",
                "#38bdf8", "fa-bell-concierge", "ASSIGNED_PROPERTY",
                "HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_REVIEWS",
                "ROOM_VIEW,ROOM_STATUS_CHANGE,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,REVIEW_VIEW"));

        // 3. PROPERTY_MANAGER
        defaults.add(upsertDefault(effectiveAgent, "PROPERTY_MANAGER",
                "Quản Lý Từng Chi Nhánh",
                "Quản lý toàn diện vận hành, sơ đồ phòng, ký hợp đồng điện tử, buồng phòng, đánh giá và đối soát chi nhánh",
                "#818cf8", "fa-building-user", "ASSIGNED_PROPERTY",
                "HOST_ROOM_TYPES,HOST_ROOMS,HOST_BOOKINGS,HOST_SERVICES,HOST_HOUSEKEEPING,HOST_CUSTOMERS,HOST_LEASES,HOST_LEDGER,HOST_PRICING,HOST_REVIEWS,HOST_AUTOMATION",
                "ROOM_TYPE_VIEW,ROOM_TYPE_CREATE,ROOM_TYPE_EDIT,ROOM_TYPE_DELETE,ROOM_VIEW,ROOM_CREATE,ROOM_EDIT,ROOM_STATUS_CHANGE,ROOM_DELETE,ROOM_IMPORT_EXCEL,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,BOOKING_VIEW,BOOKING_CREATE,BOOKING_EDIT,BOOKING_CHECKIN,BOOKING_CHECKOUT,BOOKING_CANCEL,SERVICE_VIEW,SERVICE_ORDER_CREATE,SERVICE_ITEM_CREATE,SERVICE_ITEM_EDIT,SERVICE_ITEM_DELETE,HOUSEKEEPING_VIEW,HOUSEKEEPING_DONE,HOUSEKEEPING_HISTORY_VIEW,HOUSEKEEPING_RECLEAN,MAINTENANCE_CREATE,MAINTENANCE_RESOLVE,CUSTOMER_VIEW,CUSTOMER_CREATE,CUSTOMER_EDIT,CUSTOMER_POLICE,CUSTOMER_DELETE,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE,REVIEW_VIEW,REVIEW_REPLY,AUTO_JOB_VIEW,AUTO_JOB_RUN"));

        // 4. CONTENT_STAFF
        defaults.add(upsertDefault(effectiveAgent, "CONTENT_STAFF",
                "Content Staff (Media & Đăng Sàn)",
                "Chuyên viên nội dung hình ảnh, video phòng, phản hồi đánh giá và đăng bán loại phòng lên sàn SmartStay OTA",
                "#f43f5e", "fa-camera-retro", "ALL_PROPERTIES",
                "HOST_ROOM_TYPES,HOST_ROOMS,HOST_MARKETPLACE,HOST_PRICING,HOST_REVIEWS",
                "ROOM_TYPE_VIEW,ROOM_TYPE_EDIT,ROOM_VIEW,AMENITY_MANAGE,ROOM_MARKETPLACE_POST,MARKETPLACE_VIEW,MARKETPLACE_EDIT,MARKETPLACE_DELETE,PRICING_VIEW,PRICING_VOUCHER_CREATE,REVIEW_VIEW,REVIEW_REPLY"));

        // 5. FINANCE_STAFF
        defaults.add(upsertDefault(effectiveAgent, "FINANCE_STAFF",
                "Finance Staff (Kế Toán Cơ Sở)",
                "Kiểm soát thu chi Online, rút tiền Payout, hợp đồng cọc thuê dài hạn và báo cáo tài chính lãi lỗ",
                "#34d399", "fa-file-invoice-dollar", "ALL_PROPERTIES",
                "HOST_DASHBOARD_ANALYTICS,HOST_BOOKINGS,HOST_LEASES,HOST_LEDGER,HOST_PRICING",
                "ANALYTICS_VIEW,ANALYTICS_EXPORT,BOOKING_VIEW,BOOKING_CHECKOUT,LEASE_VIEW,LEASE_CREATE,LEASE_SIGN_ELECTRONIC,LEASE_DELETE,FINANCE_VIEW,FINANCE_RECEIPT_CREATE,FINANCE_PAYMENT_CREATE,FINANCE_PAYOUT_REQUEST,FINANCE_DELETE,PRICING_VIEW,PRICING_RULE_UPDATE"));

        // 6. REPORT_STAFF
        defaults.add(upsertDefault(effectiveAgent, "REPORT_STAFF",
                "Report Staff (Chuyên Viên Số Liệu)",
                "Xem và trích xuất báo cáo doanh thu, công suất phòng và phân tích tập khách hàng",
                "#a78bfa", "fa-chart-line", "ALL_PROPERTIES",
                "HOST_DASHBOARD_ANALYTICS,HOST_CUSTOMERS,HOST_BOOKINGS",
                "ANALYTICS_VIEW,ANALYTICS_EXPORT,CUSTOMER_VIEW,BOOKING_VIEW"));

        List<AgentRoleConfig> saved = rbacRepository.saveAll(defaults);
        syncPublisher.bumpVersionAndNotify("agent-roles-reset:" + effectiveAgent);
        log.info("Seeded/reset standard RBAC & DataScope matrix ({} roles) for agent [{}]", saved.size(), effectiveAgent);

        return saved.stream()
                .map(AgentRoleConfigDTO::fromEntity)
                .collect(Collectors.toList());
    }

    private AgentRoleConfig upsertDefault(
            String effectiveAgent, String roleCode, String roleName, String description,
            String color, String icon, String dataScope, String allowedModules, String allowedActions) {
        AgentRoleConfig entity = rbacRepository.findByAgentUsernameAndRoleCode(effectiveAgent, roleCode)
                .orElse(AgentRoleConfig.builder()
                        .agentUsername(effectiveAgent)
                        .roleCode(roleCode)
                        .build());
        entity.setRoleName(roleName);
        entity.setDescription(description);
        entity.setColor(color);
        entity.setIcon(icon);
        entity.setDataScope(dataScope);
        entity.setAllowedModules(allowedModules);
        entity.setAllowedActions(allowedActions);
        entity.setIsCustom(false);
        return entity;
    }
}
