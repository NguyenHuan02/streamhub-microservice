package com.ecomer.productmanagement.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * Clean JWT / Gateway-Trust Authentication Filter for product-management-service.
 * - NO hardcoded role/PERM_* privilege escalation for MODERATOR/AGENT.
 * - NO unauthenticated Origin/Referer fallback backdoor.
 * - Populates SecurityContext strictly from HMAC-verified Gateway headers or valid JWT.
 */
@Slf4j
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    @Autowired
    private JwtTokenProvider tokenProvider;

    @Value("${rbac.internal-secret:${jwt.secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}}")
    private String internalSecret;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        try {
            // 1. Check HMAC-verified Gateway identity headers first
            String gwTs = request.getHeader("X-Gateway-Timestamp");
            String gwSig = request.getHeader("X-Gateway-Signature");
            String gwUser = request.getHeader("X-Username");
            String gwSubRole = request.getHeader("X-Sub-Role");
            String gwOwner = request.getHeader("X-Owner-Agent");
            String gwActions = request.getHeader("X-Allowed-Actions");
            String gwModules = request.getHeader("X-Allowed-Modules");

            if (StringUtils.hasText(gwUser) && GatewaySignatureUtil.verify(
                    internalSecret, gwTs, gwSig, gwUser, gwSubRole, gwOwner, gwActions, gwModules)) {

                List<SimpleGrantedAuthority> authorities = buildAuthorities(
                        request.getHeader("X-User-Roles"), gwSubRole, gwActions);
                setSecurityContext(request, gwUser, authorities);
                request.setAttribute("LIVE_ALLOWED_ACTIONS", gwActions != null ? gwActions : "");
                request.setAttribute("VERIFIED_USERNAME", gwUser);
                request.setAttribute("VERIFIED_USER_ID", request.getHeader("X-User-Id") != null ? request.getHeader("X-User-Id").trim() : "");
                request.setAttribute("VERIFIED_PARENT_AGENT_ID", request.getHeader("X-Parent-Agent-Id") != null ? request.getHeader("X-Parent-Agent-Id").trim() : "");
                request.setAttribute("VERIFIED_ROLES", request.getHeader("X-User-Roles") != null ? request.getHeader("X-User-Roles").trim() : "");
                request.setAttribute("GATEWAY_VERIFIED", Boolean.TRUE);
                filterChain.doFilter(request, response);
                return;
            }

            // 2. Otherwise verify JWT Bearer token (for direct service calls / Swagger)
            String jwt = getJwtFromRequest(request);
            if (StringUtils.hasText(jwt) && tokenProvider.isTokenValid(jwt)) {
                String username = tokenProvider.extractUsername(jwt);
                List<String> roles = tokenProvider.extractRoles(jwt);
                String subRole = tokenProvider.extractSubRole(jwt);
                String ownerAgent = tokenProvider.extractOwnerAgent(jwt);

                List<SimpleGrantedAuthority> authorities = buildAuthorities(
                        String.join(",", roles), subRole, tokenProvider.extractAllowedActions(jwt));
                setSecurityContext(request, username, authorities);

                request.setAttribute("DIRECT_USERNAME", username);
                request.setAttribute("DIRECT_ROLES", roles);
                request.setAttribute("DIRECT_SUB_ROLE", subRole);
                request.setAttribute("DIRECT_OWNER_AGENT", ownerAgent != null ? ownerAgent : username);
                request.setAttribute("VERIFIED_USERNAME", username != null ? username : "");
                request.setAttribute("VERIFIED_ROLES", String.join(",", roles));
            }
        } catch (Exception ex) {
            log.error("Could not set user authentication in security context: {}", ex.getMessage());
        }

        filterChain.doFilter(request, response);
    }

    private void setSecurityContext(HttpServletRequest request, String username,
                                    List<SimpleGrantedAuthority> authorities) {
        UserDetails userDetails = new User(username != null ? username : "anonymous", "", authorities);
        UsernamePasswordAuthenticationToken auth =
                new UsernamePasswordAuthenticationToken(userDetails, null, authorities);
        auth.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
        SecurityContextHolder.getContext().setAuthentication(auth);
    }

    private List<SimpleGrantedAuthority> buildAuthorities(String rolesCsv, String subRole, String actionsCsv) {
        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        if (StringUtils.hasText(rolesCsv)) {
            for (String r : rolesCsv.split(",")) {
                String clean = r.trim();
                if (clean.isEmpty()) continue;
                authorities.add(new SimpleGrantedAuthority(clean.startsWith("ROLE_") ? clean : "ROLE_" + clean));
            }
        }
        if (StringUtils.hasText(subRole)) {
            String clean = subRole.trim().toUpperCase();
            authorities.add(new SimpleGrantedAuthority(clean.startsWith("ROLE_") ? clean : "ROLE_" + clean));
        }
        if (StringUtils.hasText(actionsCsv)) {
            for (String a : actionsCsv.split(",")) {
                String clean = a.trim();
                if (!clean.isEmpty()) {
                    authorities.add(new SimpleGrantedAuthority(clean));
                }
            }
        }
        return authorities;
    }

    private String getJwtFromRequest(HttpServletRequest request) {
        String bearerToken = request.getHeader("Authorization");
        if (!StringUtils.hasText(bearerToken)) {
            bearerToken = request.getHeader("authorization");
        }
        if (StringUtils.hasText(bearerToken) && bearerToken.startsWith("Bearer ")) {
            return bearerToken.substring(7).trim();
        }
        return null;
    }
}
