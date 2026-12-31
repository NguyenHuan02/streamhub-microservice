package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.SignUpRequest;
import com.ecomer.usermanagement.dto.UserDTO;
import com.ecomer.usermanagement.entity.User;
import com.ecomer.usermanagement.exception.DuplicateResourceException;
import com.ecomer.usermanagement.exception.ResourceNotFoundException;
import com.ecomer.usermanagement.repository.UserRepository;
import com.ecomer.usermanagement.repository.AgentUpgradeRequestRepository;
import com.ecomer.usermanagement.entity.AgentUpgradeRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import com.ecomer.usermanagement.messaging.UserEventPublisher;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.Caching;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import com.ecomer.usermanagement.dto.PagedResponse;

@Service
@Transactional(rollbackFor = Throwable.class)
public class UserService {

    private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger(UserService.class);
    private static final java.security.SecureRandom UID_RANDOM = new java.security.SecureRandom();

    /**
     * Generates a globally unique, immutable 10-digit random numeric User ID (1000000000 - 9999999999).
     */
    public String generateUniqueUserUid() {
        for (int attempt = 0; attempt < 50; attempt++) {
            long num = 1_000_000_000L + Math.floorMod(UID_RANDOM.nextLong(), 9_000_000_000L);
            String candidate = String.valueOf(num);
            if (!userRepository.existsRawByUserUid(candidate)) {
                return candidate;
            }
        }
        throw new IllegalStateException("Không thể khởi tạo mã User ID 10 chữ số duy nhất.");
    }

    /**
     * Validates login eligibility on a raw user record (bypassing @SQLRestriction) and throws
     * role- and owner-specific Vietnamese DisabledException / LockedException messages.
     *   valid_flag = 1 -> ACTIVE
     *   valid_flag = 2 -> SOFT_DELETED ("Tài khoản của bạn đã bị xóa vĩnh viễn.")
     *   valid_flag = 3 (or isActive=false) -> LOCKED:
     *     - Staff created by Host (parentAgentId != null): contact owner's email
     *     - Host/Owner (parentAgentId == null && MODERATOR/AGENT_ADMIN): contact Admin
     *     - User/Admin managed by Admin: contact Admin
     */
    @Transactional(readOnly = true)
    public void validateAccountLoginAccess(User rawUser) {
        if (rawUser == null) return;
        Integer flag = rawUser.getValidFlag();
        if (Integer.valueOf(2).equals(flag)) {
            throw new org.springframework.security.authentication.DisabledException(
                    "Tài khoản của bạn đã bị xóa vĩnh viễn.");
        }
        if (Integer.valueOf(3).equals(flag) || Boolean.FALSE.equals(rawUser.getIsActive())) {
            if (rawUser.getParentAgentId() != null) {
                String ownerContact = userRepository.findRawById(rawUser.getParentAgentId())
                        .map(owner -> {
                            if (owner.getEmail() != null && !owner.getEmail().isBlank()) {
                                return owner.getEmail().trim();
                            }
                            return owner.getUsername();
                        })
                        .orElse(null);
                if (ownerContact != null && !ownerContact.isBlank()) {
                    throw new org.springframework.security.authentication.LockedException(
                            "Tài khoản đã bị khóa, vui lòng liên hệ chủ sở hữu: " + ownerContact);
                }
                throw new org.springframework.security.authentication.LockedException(
                        "Tài khoản đã bị khóa, vui lòng liên hệ chủ sở hữu.");
            }
            boolean isHostOwner = rawUser.getRole() == User.UserRole.MODERATOR
                    || "AGENT_ADMIN".equalsIgnoreCase(rawUser.getSubRole());
            if (isHostOwner) {
                throw new org.springframework.security.authentication.LockedException(
                        "Tài khoản của bạn đã bị khóa, bạn vui lòng liên hệ tới Admin.");
            }
            throw new org.springframework.security.authentication.LockedException(
                    "Tài khoản của bạn đã bị khóa, vui lòng liên hệ tới Admin.");
        }

        // Cascade check: if this is a sub-account (staff), block login whenever their parent Host/Owner is locked or deleted
        if (rawUser.getParentAgentId() != null) {
            User parentOwner = userRepository.findRawById(rawUser.getParentAgentId()).orElse(null);
            if (parentOwner != null) {
                Integer ownerFlag = parentOwner.getValidFlag();
                if (Integer.valueOf(2).equals(ownerFlag)) {
                    throw new org.springframework.security.authentication.DisabledException(
                            "Tài khoản của bạn đã bị khóa do tài khoản chủ sở hữu đã bị xóa vĩnh viễn.");
                }
                if (Integer.valueOf(3).equals(ownerFlag) || Boolean.FALSE.equals(parentOwner.getIsActive())) {
                    String ownerContact = (parentOwner.getEmail() != null && !parentOwner.getEmail().isBlank())
                            ? parentOwner.getEmail().trim()
                            : parentOwner.getUsername();
                    if (ownerContact != null && !ownerContact.isBlank()) {
                        throw new org.springframework.security.authentication.LockedException(
                                "Tài khoản đã bị khóa do tài khoản chủ sở hữu đang bị khóa, vui lòng liên hệ chủ sở hữu: " + ownerContact);
                    }
                    throw new org.springframework.security.authentication.LockedException(
                            "Tài khoản đã bị khóa do tài khoản chủ sở hữu đang bị khóa, vui lòng liên hệ chủ sở hữu.");
                }
            }
        }
    }

    /**
     * Returns IDs, propertyIds, and normalized propertyNames of all Host/Owner accounts
     * currently locked (valid_flag = 3 / is_active = false) or soft-deleted (valid_flag = 2)
     * so product-management-service automatically hides their OTA listings until reactivated.
     */
    @Transactional(readOnly = true)
    public java.util.Map<String, Object> getSuspendedOwnersSnapshot() {
        List<User> suspended = userRepository.findRawSuspendedOwners();
        java.util.LinkedHashSet<Long> agentIds = new java.util.LinkedHashSet<>();
        java.util.LinkedHashSet<Long> propertyIds = new java.util.LinkedHashSet<>();
        java.util.LinkedHashSet<String> propertyNames = new java.util.LinkedHashSet<>();

        for (User u : suspended) {
            if (u.getId() != null) agentIds.add(u.getId());
            if (u.getPropertyId() != null) propertyIds.add(u.getPropertyId());
            if (u.getPropertyName() != null && !u.getPropertyName().isBlank()) {
                propertyNames.add(u.getPropertyName().trim().toLowerCase(java.util.Locale.ROOT));
            }
        }
        java.util.Map<String, Object> resp = new java.util.LinkedHashMap<>();
        resp.put("agentIds", new java.util.ArrayList<>(agentIds));
        resp.put("propertyIds", new java.util.ArrayList<>(propertyIds));
        resp.put("propertyNames", new java.util.ArrayList<>(propertyNames));
        return resp;
    }

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private UserEventPublisher eventPublisher;

    @Autowired
    private AgentUpgradeRequestRepository agentUpgradeRequestRepository;

    @Cacheable(value = "users", key = "#id")
    @Transactional(readOnly = true)
    public UserDTO getUserById(Long id) {
        log.info("Fetching user with ID: {}", id);
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        return UserDTO.fromEntity(user);
    }

    @Cacheable(value = "users", key = "#username")
    @Transactional(readOnly = true)
    public UserDTO getUserByUsername(String username) {
        log.info("Fetching user with username: {}", username);
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with username: " + username));
        return UserDTO.fromEntity(user);
    }

    @Transactional(readOnly = true)
    public User getUserEntityByUsername(String identifier) {
        if (identifier == null) {
            throw new ResourceNotFoundException("Identifier cannot be null");
        }
        String trimmed = identifier.trim();
        return userRepository.findByUsername(trimmed)
                .or(() -> userRepository.findByEmail(trimmed))
                .orElseThrow(() -> new ResourceNotFoundException("User not found with username or email: " + identifier));
    }

    @Transactional(readOnly = true)
    public User getUserEntityById(Long id) {
        if (id == null) return null;
        return userRepository.findById(id).orElse(null);
    }

    @Transactional(readOnly = true)
    public List<UserDTO> getAllUsers() {
        log.info("Fetching all users");
        return userRepository.findAll()
                .stream()
                .map(UserDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public PagedResponse<UserDTO> searchUsers(String keyword, String role, String subRole, Long parentAgentId, String status, int page, int size) {
        log.info("Searching users - keyword: {}, role: {}, subRole: {}, parentAgentId: {}, status: {}, page: {}, size: {}", keyword, role, subRole, parentAgentId, status, page, size);
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        
        User.UserRole roleEnum = null;
        if (role != null && !role.isEmpty() && !role.equalsIgnoreCase("ALL")) {
            try {
                roleEnum = User.UserRole.valueOf(role.toUpperCase());
            } catch (IllegalArgumentException e) {
                log.warn("Invalid role filter: {}", role);
            }
        }
        
        Boolean isActive = null;
        if (status != null && !status.isEmpty() && !status.equalsIgnoreCase("ALL")) {
            isActive = status.equalsIgnoreCase("ACTIVE");
        }
        
        String subRoleParam = (subRole != null && !subRole.isEmpty() && !subRole.equalsIgnoreCase("ALL")) ? subRole : null;
        String keywordParam = (keyword != null && !keyword.trim().isEmpty()) ? keyword.trim() : null;
        
        Page<User> userPage = userRepository.searchUsers(keywordParam, roleEnum, subRoleParam, parentAgentId, isActive, pageable);
        
        List<UserDTO> content = userPage.getContent().stream()
                .map(UserDTO::fromEntity)
                .collect(Collectors.toList());
        
        return PagedResponse.<UserDTO>builder()
                .content(content)
                .page(userPage.getNumber())
                .size(userPage.getSize())
                .totalElements(userPage.getTotalElements())
                .totalPages(userPage.getTotalPages())
                .first(userPage.isFirst())
                .last(userPage.isLast())
                .build();
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO createUser(SignUpRequest signUpRequest) {
        log.info("Creating new user with username: {}", signUpRequest.getUsername());

        if (userRepository.existsRawByUsername(signUpRequest.getUsername())) {
            throw new DuplicateResourceException("Username already taken: " + signUpRequest.getUsername());
        }

        if (userRepository.existsRawByEmail(signUpRequest.getEmail())) {
            throw new DuplicateResourceException("Email already in use: " + signUpRequest.getEmail());
        }

        User.UserRole targetRole = User.UserRole.USER;
        if (signUpRequest.getRole() != null && !signUpRequest.getRole().isBlank()) {
            try {
                targetRole = User.UserRole.valueOf(signUpRequest.getRole().toUpperCase());
            } catch (Exception ignored) {
                if ("AGENT".equalsIgnoreCase(signUpRequest.getRole())) {
                    targetRole = User.UserRole.MODERATOR;
                }
            }
        }

        User user = User.builder()
                .userUid(generateUniqueUserUid())
                .username(signUpRequest.getUsername())
                .email(signUpRequest.getEmail())
                .password(passwordEncoder.encode(signUpRequest.getPassword()))
                .firstName(signUpRequest.getFirstName())
                .lastName(signUpRequest.getLastName())
                .phoneNumber(signUpRequest.getPhoneNumber())
                .birthDate(signUpRequest.getBirthDate())
                .role(targetRole)
                .subRole(signUpRequest.getSubRole())
                .parentAgentId(signUpRequest.getParentAgentId())
                .propertyId(signUpRequest.getPropertyId())
                .propertyName(signUpRequest.getPropertyName())
                .permissions(signUpRequest.getPermissions())
                .isActive(true)
                .validFlag(1)
                .isEmailVerified(false)
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();

        User savedUser = userRepository.save(user);
        log.info("User created successfully with ID: {}", savedUser.getId());

        // Publish user creation event
        eventPublisher.publishUserCreatedEvent(savedUser);

        // If user registered as Host/Partner (PENDING_AGENT), save to agent_upgrade_requests table AND publish real-time event
        if ("PENDING_AGENT".equalsIgnoreCase(savedUser.getSubRole()) || 
            (savedUser.getPropertyName() != null && !savedUser.getPropertyName().trim().isEmpty())) {
            
            // Không nuốt exception: nếu lưu AgentUpgradeRequest lỗi -> rollback toàn bộ (kể cả User đã tạo)
            AgentUpgradeRequest upgradeReq = AgentUpgradeRequest.builder()
                    .userId(savedUser.getId())
                    .username(savedUser.getUsername())
                    .email(savedUser.getEmail())
                    .fullName((savedUser.getFirstName() + " " + savedUser.getLastName()).trim())
                    .channelName(savedUser.getPropertyName() != null ? savedUser.getPropertyName() : savedUser.getUsername() + " Property")
                    .reason("Đăng ký mới phân khúc Chủ Cơ Sở Lưu Trú: " + (savedUser.getPropertyName() != null ? savedUser.getPropertyName() : ""))
                    .status(AgentUpgradeRequest.RequestStatus.PENDING)
                    .build();
            agentUpgradeRequestRepository.save(upgradeReq);
            log.info("Automatically created AgentUpgradeRequest record ID: {} for user: {}", upgradeReq.getId(), savedUser.getUsername());

            eventPublisher.publishHostRequestCreatedEvent(savedUser, savedUser.getPropertyName(), null);
        }

        return UserDTO.fromEntity(savedUser);
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO updateUser(Long id, UserDTO userDTO) {
        log.info("Updating user with ID: {}", id);
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));

        if (userDTO.getFirstName() != null) {
            user.setFirstName(userDTO.getFirstName());
        }
        if (userDTO.getLastName() != null) {
            user.setLastName(userDTO.getLastName());
        }
        if (userDTO.getEmail() != null && !userDTO.getEmail().isBlank()
                && !userDTO.getEmail().trim().equalsIgnoreCase(user.getEmail())) {
            String nextEmail = userDTO.getEmail().trim();
            if (userRepository.existsRawByEmail(nextEmail)) {
                throw new DuplicateResourceException("Email already in use: " + nextEmail);
            }
            user.setEmail(nextEmail);
        }
        if (userDTO.getPassword() != null && !userDTO.getPassword().isBlank()) {
            user.setPassword(passwordEncoder.encode(userDTO.getPassword()));
        }
        if (userDTO.getPhoneNumber() != null) {
            user.setPhoneNumber(userDTO.getPhoneNumber());
        }
        if (userDTO.getIdentityCard() != null) {
            user.setIdentityCard(userDTO.getIdentityCard());
        }
        if (userDTO.getAddress() != null) {
            user.setAddress(userDTO.getAddress());
        }
        if (userDTO.getBirthDate() != null) {
            user.setBirthDate(userDTO.getBirthDate());
        }
        // Note: user.userUid is strictly immutable and must never be modified here.
        if (userDTO.getIsActive() != null && !Integer.valueOf(2).equals(user.getValidFlag())) {
            boolean nextActive = Boolean.TRUE.equals(userDTO.getIsActive());
            user.setIsActive(nextActive);
            user.setValidFlag(nextActive ? 1 : 3);
            if (!nextActive) {
                user.setIsOnline(false);
            }
        }
        if (userDTO.getRole() != null && userDTO.getRole() != user.getRole()) {
            if (userDTO.getRole() == User.UserRole.USER && user.getRole() == User.UserRole.MODERATOR) {
                agentUpgradeRequestRepository.findTopByUserIdOrderByCreatedAtDesc(user.getId())
                    .ifPresent(req -> {
                        if (req.getStatus() == AgentUpgradeRequest.RequestStatus.APPROVED) {
                            req.setStatus(AgentUpgradeRequest.RequestStatus.REJECTED);
                            req.setAdminNote("Quyền Creator đã bị thu hồi bởi Admin.");
                            agentUpgradeRequestRepository.save(req);
                        }
                    });
            }
            user.setRole(userDTO.getRole());
        }
        if (userDTO.getSubRole() != null) {
            user.setSubRole(userDTO.getSubRole());
        }
        if (userDTO.getParentAgentId() != null) {
            user.setParentAgentId(userDTO.getParentAgentId());
        }
        if (userDTO.getPropertyId() != null) {
            user.setPropertyId(userDTO.getPropertyId());
        }
        if (userDTO.getPropertyName() != null) {
            user.setPropertyName(userDTO.getPropertyName());
        }
        if (userDTO.getPermissions() != null) {
            user.setPermissions(userDTO.getPermissions());
        }

        user.setUpdatedAt(LocalDateTime.now());
        User updatedUser = userRepository.save(user);

        // Publish user updated event
        eventPublisher.publishUserUpdatedEvent(updatedUser);

        return UserDTO.fromEntity(updatedUser);
    }

    @CacheEvict(value = "users", allEntries = true)
    public void deleteUser(Long id) {
        log.info("Deleting user with ID: {}", id);

        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof User) {
            User currentUser = (User) auth.getPrincipal();
            if (currentUser.getId().equals(id)) {
                throw new AccessDeniedException("You cannot delete your own account.");
            }
        }

        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        // Enterprise soft-delete: update valid_flag = 2 & lock account instead of physical delete
        user.setValidFlag(2);
        user.setIsActive(false);
        user.setIsOnline(false);
        user.setUpdatedAt(LocalDateTime.now());
        userRepository.save(user);

        // Publish user deletion event
        eventPublisher.publishUserDeletedEvent(user);
    }

    @Caching(evict = {
        @CacheEvict(value = "users", key = "#user.id"),
        @CacheEvict(value = "users", key = "#user.username")
    })
    public void updateLastLogin(User user) {
        log.info("Updating last login for user ID: {}", user.getId());
        User existingUser = userRepository.findById(user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + user.getId()));
        existingUser.setLastLogin(LocalDateTime.now());
        existingUser.setIsOnline(true);
        userRepository.save(existingUser);
    }

    @CacheEvict(value = "users", allEntries = true)
    public void updateOnlineStatus(Long id, boolean isOnline) {
        log.info("Updating online status to {} for user ID: {}", isOnline, id);
        User user = userRepository.findById(id).orElse(null);
        if (user != null) {
            user.setIsOnline(isOnline);
            userRepository.save(user);
        }
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO activateUser(Long id) {
        log.info("Activating user with ID: {}", id);
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (Integer.valueOf(2).equals(user.getValidFlag())) {
            throw new AccessDeniedException("Không thể mở khóa tài khoản đã bị xóa vĩnh viễn.");
        }
        user.setIsActive(true);
        user.setValidFlag(1);
        user.setUpdatedAt(LocalDateTime.now());
        User updatedUser = userRepository.save(user);
        
        // Publish update event to notify active sessions
        eventPublisher.publishUserUpdatedEvent(updatedUser);
        
        return UserDTO.fromEntity(updatedUser);
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO deactivateUser(Long id) {
        log.info("Deactivating (locking valid_flag=3) user with ID: {}", id);

        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof User) {
            User currentUser = (User) auth.getPrincipal();
            if (currentUser.getId().equals(id)) {
                throw new AccessDeniedException("You cannot deactivate your own account.");
            }
        }

        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (Integer.valueOf(2).equals(user.getValidFlag())) {
            throw new AccessDeniedException("Tài khoản đã bị xóa vĩnh viễn.");
        }
        user.setIsActive(false);
        user.setValidFlag(3);
        user.setIsOnline(false);
        user.setUpdatedAt(LocalDateTime.now());
        User updatedUser = userRepository.save(user);

        // If locking a Host/Owner, mark all their staff offline (preserve each staff's own valid_flag so unlocking owner restores them cleanly)
        if (updatedUser.getParentAgentId() == null) {
            List<User> staffList = userRepository.findByParentAgentId(updatedUser.getId());
            for (User staff : staffList) {
                if (Boolean.TRUE.equals(staff.getIsOnline())) {
                    staff.setIsOnline(false);
                    userRepository.save(staff);
                }
            }
        }
        
        // Publish update event to notify active sessions
        eventPublisher.publishUserUpdatedEvent(updatedUser);
        
        return UserDTO.fromEntity(updatedUser);
    }

    /**
     * Get all Main Agents and their hierarchical staff members
     */
    @Transactional(readOnly = true)
    public List<com.ecomer.usermanagement.dto.AgentHierarchyDTO> getAgentHierarchy() {
        log.info("Fetching agent hierarchy with parent-child structure");
        List<User> allUsers = userRepository.findAll();

        // Filter main agents: role is MODERATOR/ADMIN or subRole is AGENT_ADMIN or parentAgentId is null with AGENT role
        List<User> mainAgents = allUsers.stream()
                .filter(u -> (u.getRole() == User.UserRole.MODERATOR || "AGENT_ADMIN".equalsIgnoreCase(u.getSubRole())) && u.getParentAgentId() == null)
                .collect(Collectors.toList());

        return mainAgents.stream().map(main -> {
            List<UserDTO> staff = allUsers.stream()
                    .filter(u -> main.getId().equals(u.getParentAgentId()))
                    .map(UserDTO::fromEntity)
                    .collect(Collectors.toList());

            return com.ecomer.usermanagement.dto.AgentHierarchyDTO.builder()
                    .mainAgent(UserDTO.fromEntity(main))
                    .propertyId(main.getPropertyId())
                    .propertyName(main.getPropertyName())
                    .staffMembers(staff)
                    .staffCount(staff.size())
                    .build();
        }).collect(Collectors.toList());
    }

    /**
     * Get list of staff accounts belonging to a specific Main Agent
     */
    @Transactional(readOnly = true)
    public List<UserDTO> getStaffByParentAgent(Long parentAgentId) {
        log.info("Fetching staff members for parent agent ID: {}", parentAgentId);
        return userRepository.findByParentAgentId(parentAgentId)
                .stream()
                .map(UserDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Resolve all active usernames (Main Agent + Receptionists/Staff) responsible for a specific property/agent.
     * Strictly excludes platform ADMIN / SUPER_ADMIN accounts so each property owner only receives
     * room/booking/automation notifications for their own managed properties.
     */
    @Transactional(readOnly = true)
    public List<String> getTeamUsernamesForPropertyOrAgent(Long propertyId, Long agentId) {
        java.util.LinkedHashSet<String> usernames = new java.util.LinkedHashSet<>();
        List<User> allUsers = userRepository.findAll();
        for (User u : allUsers) {
            if (Boolean.FALSE.equals(u.getIsActive()) || u.getUsername() == null || u.getUsername().isBlank()) {
                continue;
            }
            // Strictly exclude platform Admin / Super Admin accounts from property-level room/booking notifications
            if (u.getRole() == User.UserRole.ADMIN
                    || "SUPER_ADMIN".equalsIgnoreCase(u.getSubRole())
                    || "ADMIN".equalsIgnoreCase(u.getSubRole())
                    || "admin".equalsIgnoreCase(u.getUsername().trim())) {
                continue;
            }
            boolean matchOwner = agentId != null && agentId.equals(u.getId());
            boolean matchStaffOfOwner = agentId != null && agentId.equals(u.getParentAgentId());
            boolean matchProperty = propertyId != null && propertyId.equals(u.getPropertyId())
                    && (u.getRole() == User.UserRole.MODERATOR
                        || (u.getSubRole() != null && !u.getSubRole().isBlank()));
            if (matchOwner || matchStaffOfOwner || matchProperty) {
                usernames.add(u.getUsername().trim());
            }
        }
        return new java.util.ArrayList<>(usernames);
    }

    /**
     * Create a new sub-staff account directly linked to a Main Agent
     */
    @CacheEvict(value = "users", allEntries = true)
    public UserDTO createStaffForAgent(Long parentAgentId, com.ecomer.usermanagement.dto.CreateStaffRequest request) {
        log.info("Creating new staff account [{}] for parent agent ID: {}", request.getUsername(), parentAgentId);

        User parentAgent = userRepository.findById(parentAgentId)
                .orElseThrow(() -> new ResourceNotFoundException("Parent Agent not found with id: " + parentAgentId));

        if (userRepository.existsRawByUsername(request.getUsername())) {
            throw new DuplicateResourceException("Username already taken: " + request.getUsername());
        }

        if (request.getEmail() != null && !request.getEmail().trim().isEmpty() && userRepository.existsRawByEmail(request.getEmail())) {
            throw new DuplicateResourceException("Email already in use: " + request.getEmail());
        }

        Long assignedPropertyId = request.getPropertyId() != null ? request.getPropertyId() : parentAgent.getPropertyId();
        String assignedPropertyName = request.getPropertyName() != null ? request.getPropertyName() : parentAgent.getPropertyName();

        User staff = User.builder()
                .userUid(generateUniqueUserUid())
                .username(request.getUsername())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .firstName(request.getFirstName())
                .lastName(request.getLastName())
                .phoneNumber(request.getPhoneNumber())
                .identityCard(request.getIdentityCard())
                .address(request.getAddress())
                .role(User.UserRole.MODERATOR)
                .subRole(request.getSubRole() != null ? request.getSubRole() : "BOOKING_STAFF")
                .permissions(request.getPermissions())
                .parentAgentId(parentAgent.getId())
                .propertyId(assignedPropertyId)
                .propertyName(assignedPropertyName)
                .isActive(true)
                .validFlag(1)
                .isEmailVerified(true)
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();

        User savedStaff = userRepository.save(staff);
        log.info("Staff created successfully with ID: {} under parent Agent: {}", savedStaff.getId(), parentAgent.getUsername());

        eventPublisher.publishUserCreatedEvent(savedStaff);
        return UserDTO.fromEntity(savedStaff);
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO updateUserPermissions(Long id, String permissions) {
        log.info("Updating permissions for user ID: {} to [{}]", id, permissions);
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        user.setPermissions(permissions);
        user.setUpdatedAt(LocalDateTime.now());
        User saved = userRepository.save(user);
        return UserDTO.fromEntity(saved);
    }

    @CacheEvict(value = "users", allEntries = true)
    public void changePassword(String username, String currentPassword, String newPassword) {
        if (newPassword == null || newPassword.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất 6 ký tự.");
        }
        User user = getUserEntityByUsername(username);
        if (currentPassword == null || !passwordEncoder.matches(currentPassword, user.getPassword())) {
            throw new IllegalArgumentException("Mật khẩu hiện tại không chính xác.");
        }
        user.setPassword(passwordEncoder.encode(newPassword));
        user.setUpdatedAt(LocalDateTime.now());
        userRepository.save(user);
        log.info("Changed password successfully for user: {}", username);
    }
}
