package com.ecomer.usermanagement.dto;

import com.ecomer.usermanagement.entity.AgentRoleConfig;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AgentRoleConfigDTO {
    private Long id;
    private String agentUsername;
    private String roleCode;
    private String roleName;
    private String description;
    private String color;
    private String icon;
    private String dataScope;
    private List<String> allowedModules;
    private List<String> allowedActions;
    private Boolean isCustom;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getAgentUsername() { return agentUsername; }
    public void setAgentUsername(String agentUsername) { this.agentUsername = agentUsername; }

    public String getRoleCode() { return roleCode; }
    public void setRoleCode(String roleCode) { this.roleCode = roleCode; }

    public String getRoleName() { return roleName; }
    public void setRoleName(String roleName) { this.roleName = roleName; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public String getIcon() { return icon; }
    public void setIcon(String icon) { this.icon = icon; }

    public String getDataScope() { return dataScope; }
    public void setDataScope(String dataScope) { this.dataScope = dataScope; }

    public List<String> getAllowedModules() { return allowedModules; }
    public void setAllowedModules(List<String> allowedModules) { this.allowedModules = allowedModules; }

    public List<String> getAllowedActions() { return allowedActions; }
    public void setAllowedActions(List<String> allowedActions) { this.allowedActions = allowedActions; }

    public Boolean getIsCustom() { return isCustom; }
    public void setIsCustom(Boolean isCustom) { this.isCustom = isCustom; }

    public static AgentRoleConfigDTO fromEntity(AgentRoleConfig entity) {
        if (entity == null) return null;
        List<String> modules = (entity.getAllowedModules() != null && !entity.getAllowedModules().isBlank())
                ? Arrays.stream(entity.getAllowedModules().split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .collect(Collectors.toList())
                : Collections.emptyList();

        List<String> actions = (entity.getAllowedActions() != null)
                ? (!entity.getAllowedActions().isBlank()
                        ? Arrays.stream(entity.getAllowedActions().split(","))
                                .map(String::trim)
                                .filter(s -> !s.isEmpty())
                                .collect(Collectors.toList())
                        : Collections.emptyList())
                : null;

        AgentRoleConfigDTO dto = new AgentRoleConfigDTO();
        dto.setId(entity.getId());
        dto.setAgentUsername(entity.getAgentUsername());
        dto.setRoleCode(entity.getRoleCode());
        dto.setRoleName(entity.getRoleName());
        dto.setDescription(entity.getDescription());
        dto.setColor(entity.getColor());
        dto.setIcon(entity.getIcon());
        dto.setDataScope(entity.getDataScope());
        dto.setAllowedModules(modules);
        dto.setAllowedActions(actions);
        dto.setIsCustom(entity.getIsCustom());
        return dto;
    }
}
