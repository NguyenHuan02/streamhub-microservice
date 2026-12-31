package com.ecomer.usermanagement.dto;

import com.ecomer.usermanagement.entity.User;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserDTO implements java.io.Serializable {
    private static final long serialVersionUID = 1L;
    private Long id;
    private String userUid;
    private String username;
    private String email;
    private String firstName;
    private String lastName;

    private String phoneNumber;
    private String identityCard;
    private String address;

    private User.UserRole role;
    private String subRole;
    private Long parentAgentId;
    private Long propertyId;
    private String propertyName;
    private String permissions;
    private Boolean isActive;
    private Integer validFlag;
    private String password; // Write-only for admin/agent password reset, never populated in fromEntity
    private Boolean isEmailVerified;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private LocalDateTime lastLogin;
    private Boolean isOnline;
    private LocalDate birthDate;
    private String vipTier;
    private Integer vipPoints;
    private java.math.BigDecimal vipTotalSpent;
    private Integer vipCompletedTrips;
    private LocalDateTime vipExpiresAt;
    private String authProvider;
    private String googleId;
    private String avatarUrl;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getUserUid() { return userUid; }
    public void setUserUid(String userUid) { this.userUid = userUid; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getPhoneNumber() { return phoneNumber; }
    public void setPhoneNumber(String phoneNumber) { this.phoneNumber = phoneNumber; }

    public User.UserRole getRole() { return role; }
    public void setRole(User.UserRole role) { this.role = role; }

    public String getSubRole() { return subRole; }
    public void setSubRole(String subRole) { this.subRole = subRole; }

    public Long getParentAgentId() { return parentAgentId; }
    public void setParentAgentId(Long parentAgentId) { this.parentAgentId = parentAgentId; }

    public Long getPropertyId() { return propertyId; }
    public void setPropertyId(Long propertyId) { this.propertyId = propertyId; }

    public String getPropertyName() { return propertyName; }
    public void setPropertyName(String propertyName) { this.propertyName = propertyName; }

    public String getPermissions() { return permissions; }
    public void setPermissions(String permissions) { this.permissions = permissions; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }

    public Boolean getIsEmailVerified() { return isEmailVerified; }
    public void setIsEmailVerified(Boolean isEmailVerified) { this.isEmailVerified = isEmailVerified; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public LocalDateTime getLastLogin() { return lastLogin; }
    public void setLastLogin(LocalDateTime lastLogin) { this.lastLogin = lastLogin; }

    public Boolean getIsOnline() { return isOnline; }
    public void setIsOnline(Boolean isOnline) { this.isOnline = isOnline; }

    public LocalDate getBirthDate() { return birthDate; }
    public void setBirthDate(LocalDate birthDate) { this.birthDate = birthDate; }

    public static UserDTO fromEntity(User user) {
        if (user == null) return null;
        return UserDTO.builder()
                .id(user.getId())
                .userUid(user.getUserUid())
                .username(user.getUsername())
                .email(user.getEmail())
                .firstName(user.getFirstName())
                .lastName(user.getLastName())
                .phoneNumber(user.getPhoneNumber())
                .identityCard(user.getIdentityCard())
                .address(user.getAddress())
                .role(user.getRole())
                .subRole(user.getSubRole())
                .parentAgentId(user.getParentAgentId())
                .propertyId(user.getPropertyId())
                .propertyName(user.getPropertyName())
                .permissions(user.getPermissions())
                .isActive(user.getIsActive())
                .validFlag(user.getValidFlag() != null ? user.getValidFlag() : 1)
                .isEmailVerified(user.getIsEmailVerified())
                .createdAt(user.getCreatedAt())
                .updatedAt(user.getUpdatedAt())
                .lastLogin(user.getLastLogin())
                .isOnline(user.getIsOnline())
                .birthDate(user.getBirthDate())
                .vipTier(user.getVipTier() != null ? user.getVipTier() : "MEMBER")
                .vipPoints(user.getVipPoints() != null ? user.getVipPoints() : 0)
                .vipTotalSpent(user.getVipTotalSpent() != null ? user.getVipTotalSpent() : java.math.BigDecimal.ZERO)
                .vipCompletedTrips(user.getVipCompletedTrips() != null ? user.getVipCompletedTrips() : 0)
                .vipExpiresAt(user.getVipExpiresAt())
                .authProvider(user.getAuthProvider() != null ? user.getAuthProvider() : "LOCAL")
                .googleId(user.getGoogleId())
                .avatarUrl(user.getAvatarUrl())
                .build();
    }
}
