package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.User;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;

@Service
@Slf4j
public class CustomUserDetailsService implements UserDetailsService {

    @Autowired
    private UserService userService;

    @Autowired
    private AgentRbacService agentRbacService;

    @Override
    @Transactional(readOnly = true)
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        log.debug("Loading user details for username: {}", username);
        try {
            User user = userService.getUserEntityByUsername(username);
            enrichDynamicRbac(user);
            return user;
        } catch (Exception ex) {
            log.error("User not found: {}", username);
            throw new UsernameNotFoundException("User not found with username: " + username);
        }
    }

    /**
     * Dynamically resolves ownerAgentUsername, effectiveModules and effectiveActions
     * strictly from DB (platform_role_configs / agent_role_configs) into @Transient fields
     * without mutating the JPA entity's persisted columns.
     */
    public void enrichDynamicRbac(User user) {
        if (user == null) return;

        String ownerAgent = agentRbacService.resolveHostUsername(user.getUsername());
        user.setOwnerAgentUsername(ownerAgent);

        String effectiveSubRole = (user.getSubRole() != null && !user.getSubRole().isBlank())
                ? user.getSubRole().trim().toUpperCase()
                : (user.getRole() != null ? user.getRole().name() : "USER");

        if (user.getRole() == User.UserRole.ADMIN &&
                ("SUPER_ADMIN".equalsIgnoreCase(effectiveSubRole) || "ADMIN".equalsIgnoreCase(effectiveSubRole))) {
            user.setEffectiveActions("*");
            user.setEffectiveModules("*");
            return;
        }

        Set<String> actions = agentRbacService.resolveEffectiveActions(user.getUsername(), effectiveSubRole);
        Set<String> modules = agentRbacService.resolveEffectiveModules(user.getUsername(), effectiveSubRole);

        user.setEffectiveActions(String.join(",", actions));
        user.setEffectiveModules(String.join(",", modules));
    }
}
