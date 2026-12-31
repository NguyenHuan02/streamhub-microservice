package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.Collections;

@Entity
@Table(name = "users")
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag <> 2)")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User implements UserDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_uid", unique = true, updatable = false, length = 10)
    private String userUid;

    @Column(unique = true, nullable = false)
    private String username;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(nullable = false)
    private String password;

    @Column(name = "first_name")
    private String firstName;

    @Column(name = "last_name")
    private String lastName;


    @Column(name = "phone_number")
    private String phoneNumber;

    @Column(name = "identity_card")
    private String identityCard;

    @Column(name = "address", columnDefinition = "TEXT")
    private String address;


    @Column(name = "birth_date")
    private java.time.LocalDate birthDate;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private UserRole role = UserRole.USER;

    @Column(name = "sub_role")
    private String subRole;

    @Column(name = "parent_agent_id")
    private Long parentAgentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "property_name")
    private String propertyName;

    @Column(name = "permissions", length = 2048)
    private String permissions;

    @Column(name = "is_active")
    @Builder.Default
    private Boolean isActive = true;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED, 3 = LOCKED

    @Column(name = "is_email_verified")
    @Builder.Default
    private Boolean isEmailVerified = false;

    @Column(name = "created_at")
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    @Column(name = "updated_at")
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    @Column(name = "last_login")
    private LocalDateTime lastLogin;

    @Column(name = "is_online")
    @Builder.Default
    private Boolean isOnline = false;

    @Column(name = "vip_tier", length = 32)
    @Builder.Default
    private String vipTier = "MEMBER"; // MEMBER, SILVER, GOLD, PLATINUM, DIAMOND

    @Column(name = "vip_points")
    @Builder.Default
    private Integer vipPoints = 0;

    @Column(name = "vip_total_spent", precision = 15, scale = 2)
    @Builder.Default
    private java.math.BigDecimal vipTotalSpent = java.math.BigDecimal.ZERO;

    @Column(name = "vip_completed_trips")
    @Builder.Default
    private Integer vipCompletedTrips = 0;

    @Column(name = "vip_expires_at")
    private LocalDateTime vipExpiresAt;

    @Column(name = "auth_provider", length = 24)
    @Builder.Default
    private String authProvider = "LOCAL"; // LOCAL, GOOGLE

    @Column(name = "google_id", unique = true, length = 128)
    private String googleId;

    @Column(name = "avatar_url", length = 512)
    private String avatarUrl;

    /** Transient DB-resolved RBAC context (never persisted back to users.permissions column) */
    @Transient
    private String ownerAgentUsername;

    @Transient
    private String effectiveActions;

    @Transient
    private String effectiveModules;

    private static final java.security.SecureRandom UID_RANDOM = new java.security.SecureRandom();

    @PrePersist
    private void prePersist() {
        if (this.userUid == null || this.userUid.isBlank()) {
            long num = 1_000_000_000L + Math.floorMod(UID_RANDOM.nextLong(), 9_000_000_000L);
            this.userUid = String.valueOf(num);
        }
        if (this.validFlag == null) {
            this.validFlag = Boolean.FALSE.equals(this.isActive) ? 3 : 1;
        }
        if (this.createdAt == null) {
            this.createdAt = LocalDateTime.now();
        }
        if (this.updatedAt == null) {
            this.updatedAt = LocalDateTime.now();
        }
    }

    @PreUpdate
    private void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        java.util.List<GrantedAuthority> authorities = new java.util.ArrayList<>();
        if (role != null) {
            authorities.add(new SimpleGrantedAuthority("ROLE_" + role.name()));
        }
        if (subRole != null && !subRole.trim().isEmpty()) {
            String cleanSubRole = subRole.trim().toUpperCase();
            authorities.add(new SimpleGrantedAuthority("ROLE_" + cleanSubRole));
        }

        // Dynamic DB-resolved action permissions (from agent_role_configs / platform_role_configs)
        String sourcePerms = (effectiveActions != null && !effectiveActions.trim().isEmpty())
                ? effectiveActions
                : permissions;
        if (sourcePerms != null && !sourcePerms.trim().isEmpty()) {
            for (String p : sourcePerms.split(",")) {
                String clean = p.trim();
                if (!clean.isEmpty() && authorities.stream().noneMatch(a -> a.getAuthority().equals(clean))) {
                    authorities.add(new SimpleGrantedAuthority(clean));
                }
            }
        }

        return authorities;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getUserUid() { return userUid; }
    public void setUserUid(String userUid) {
        // Immutable once assigned
        if (this.userUid == null || this.userUid.isBlank()) {
            this.userUid = userUid;
        }
    }

    @Override
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    @Override
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getPhoneNumber() { return phoneNumber; }
    public void setPhoneNumber(String phoneNumber) { this.phoneNumber = phoneNumber; }

    public java.time.LocalDate getBirthDate() { return birthDate; }
    public void setBirthDate(java.time.LocalDate birthDate) { this.birthDate = birthDate; }

    public UserRole getRole() { return role; }
    public void setRole(UserRole role) { this.role = role; }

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

    public Integer getValidFlag() { return validFlag; }
    public void setValidFlag(Integer validFlag) { this.validFlag = validFlag; }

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

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return Boolean.TRUE.equals(this.isActive) && (this.validFlag == null || this.validFlag == 1);
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return Boolean.TRUE.equals(this.isActive) && (this.validFlag == null || this.validFlag == 1);
    }

    public enum UserRole {
        USER, ADMIN, MODERATOR
    }
}
