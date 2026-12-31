package com.ecomer.usermanagement.dto;

import lombok.*;

import java.util.List;
import java.util.Map;

/**
 * Full DB-driven RBAC snapshot consumed by API Gateway and downstream services.
 * Replaces all hardcoded role lists / ACTION_MAP constants across microservices.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RbacSnapshotDTO {

    private long version;
    private List<ApiEndpointPermissionDTO> endpoints;
    private List<AgentRoleConfigDTO> agentRoles;
    private List<PlatformRoleConfigDTO> platformRoles;
    private Map<String, String> actionModuleMap;
}
