package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "agent_role_configs", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"agent_username", "role_code"})
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AgentRoleConfig {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "agent_username", nullable = false)
    private String agentUsername;

    @Column(name = "role_code", nullable = false)
    private String roleCode;

    @Column(name = "role_name", nullable = false)
    private String roleName;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "color", length = 30)
    @Builder.Default
    private String color = "#38bdf8";

    @Column(name = "icon", length = 50)
    @Builder.Default
    private String icon = "fa-user-tag";

    @Column(name = "data_scope", nullable = false, length = 50)
    @Builder.Default
    private String dataScope = "ASSIGNED_PROPERTY"; // ALL_PROPERTIES | ASSIGNED_PROPERTY | PERSONAL_RECORDS

    @Column(name = "allowed_modules", columnDefinition = "TEXT")
    private String allowedModules; // Comma-separated module codes

    @Column(name = "allowed_actions", columnDefinition = "TEXT")
    private String allowedActions; // Comma-separated action codes

    @Column(name = "is_custom")
    @Builder.Default
    private Boolean isCustom = false;

    @Column(name = "created_at")
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at")
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    @PreUpdate
    private void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }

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

    public String getAllowedModules() { return allowedModules; }
    public void setAllowedModules(String allowedModules) { this.allowedModules = allowedModules; }

    public String getAllowedActions() { return allowedActions; }
    public void setAllowedActions(String allowedActions) { this.allowedActions = allowedActions; }

    public Boolean getIsCustom() { return isCustom; }
    public void setIsCustom(Boolean isCustom) { this.isCustom = isCustom; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
