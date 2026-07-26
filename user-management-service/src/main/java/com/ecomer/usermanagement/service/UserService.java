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

@Service
@Slf4j
@Transactional
public class UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private UserEventPublisher eventPublisher;

    @Autowired
    private AgentUpgradeRequestRepository agentUpgradeRequestRepository;

    @Cacheable(value = "users", key = "#id")
    public UserDTO getUserById(Long id) {
        log.info("Fetching user with ID: {}", id);
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        return UserDTO.fromEntity(user);
    }

    @Cacheable(value = "users", key = "#username")
    public UserDTO getUserByUsername(String username) {
        log.info("Fetching user with username: {}", username);
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with username: " + username));
        return UserDTO.fromEntity(user);
    }

    public User getUserEntityByUsername(String username) {
        return userRepository.findByUsername(username)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with username: " + username));
    }

    public List<UserDTO> getAllUsers() {
        log.info("Fetching all users");
        return userRepository.findAll()
                .stream()
                .map(UserDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO createUser(SignUpRequest signUpRequest) {
        log.info("Creating new user with username: {}", signUpRequest.getUsername());

        if (userRepository.existsByUsername(signUpRequest.getUsername())) {
            throw new DuplicateResourceException("Username already taken: " + signUpRequest.getUsername());
        }

        if (userRepository.existsByEmail(signUpRequest.getEmail())) {
            throw new DuplicateResourceException("Email already in use: " + signUpRequest.getEmail());
        }

        User user = User.builder()
                .username(signUpRequest.getUsername())
                .email(signUpRequest.getEmail())
                .password(passwordEncoder.encode(signUpRequest.getPassword()))
                .firstName(signUpRequest.getFirstName())
                .lastName(signUpRequest.getLastName())
                .phoneNumber(signUpRequest.getPhoneNumber())
                .birthDate(signUpRequest.getBirthDate())
                .role(User.UserRole.USER)
                .isActive(true)
                .isEmailVerified(false)
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();

        User savedUser = userRepository.save(user);
        log.info("User created successfully with ID: {}", savedUser.getId());

        // Publish user creation event
        eventPublisher.publishUserCreatedEvent(savedUser);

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
        if (userDTO.getPhoneNumber() != null) {
            user.setPhoneNumber(userDTO.getPhoneNumber());
        }
        if (userDTO.getBirthDate() != null) {
            user.setBirthDate(userDTO.getBirthDate());
        }
        if (userDTO.getIsActive() != null) {
            user.setIsActive(userDTO.getIsActive());
        }
        if (userDTO.getRole() != null && userDTO.getRole() != user.getRole()) {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            if (auth == null || !auth.getAuthorities().stream()
                    .anyMatch(a -> a.getAuthority().equals("ROLE_ADMIN"))) {
                throw new AccessDeniedException("Only ADMIN can change user roles");
            }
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
        userRepository.delete(user);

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
        user.setIsActive(true);
        User updatedUser = userRepository.save(user);
        
        // Publish update event to notify active sessions
        eventPublisher.publishUserUpdatedEvent(updatedUser);
        
        return UserDTO.fromEntity(updatedUser);
    }

    @CacheEvict(value = "users", allEntries = true)
    public UserDTO deactivateUser(Long id) {
        log.info("Deactivating user with ID: {}", id);

        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof User) {
            User currentUser = (User) auth.getPrincipal();
            if (currentUser.getId().equals(id)) {
                throw new AccessDeniedException("You cannot deactivate your own account.");
            }
        }

        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        user.setIsActive(false);
        User updatedUser = userRepository.save(user);
        
        // Publish update event to notify active sessions
        eventPublisher.publishUserUpdatedEvent(updatedUser);
        
        return UserDTO.fromEntity(updatedUser);
    }
}
