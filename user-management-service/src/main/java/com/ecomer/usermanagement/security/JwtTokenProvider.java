package com.ecomer.usermanagement.security;

import com.ecomer.usermanagement.entity.User;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jws;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Component
@Slf4j
public class JwtTokenProvider {

    @Value("${jwt.secret}")
    private String jwtSecret;

    @Value("${jwt.expiration}")
    private long jwtExpiration;

    @Value("${jwt.refresh-expiration}")
    private long refreshTokenExpiration;

    private SecretKey getSigningKey() {
        return Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
    }

    public String generateAccessToken(UserDetails userDetails) {
        List<String> roles = userDetails.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .distinct()
                .collect(Collectors.toList());

        Long userId = null;
        String subRole = null;
        Long parentAgentId = null;
        Long propertyId = null;
        String propertyName = null;
        String ownerAgent = null;
        String allowedActions = "";
        String allowedModules = "";

        if (userDetails instanceof User user) {
            userId = user.getId();
            subRole = (user.getSubRole() != null && !user.getSubRole().isBlank())
                    ? user.getSubRole().trim().toUpperCase()
                    : (user.getRole() != null ? user.getRole().name() : "USER");
            parentAgentId = user.getParentAgentId();
            propertyId = user.getPropertyId();
            propertyName = user.getPropertyName();
            ownerAgent = (user.getOwnerAgentUsername() != null && !user.getOwnerAgentUsername().isBlank())
                    ? user.getOwnerAgentUsername()
                    : user.getUsername();

            // Only Platform SUPER_ADMIN gets platform wildcard "*".
            // AGENT_ADMIN and all other roles get their exact DB-resolved permissions.
            boolean isPlatformSuperAdmin = (user.getRole() == User.UserRole.ADMIN
                    && ("SUPER_ADMIN".equalsIgnoreCase(subRole) || "ADMIN".equalsIgnoreCase(subRole)));

            if (isPlatformSuperAdmin) {
                allowedActions = "*";
                allowedModules = "*";
            } else {
                allowedActions = user.getEffectiveActions() != null ? user.getEffectiveActions().trim() : "";
                allowedModules = user.getEffectiveModules() != null ? user.getEffectiveModules().trim() : "";
            }
        }

        return Jwts.builder()
                .subject(userDetails.getUsername())
                .claim("userId", userId)
                .claim("roles", roles)
                .claim("subRole", subRole)
                .claim("ownerAgent", ownerAgent)
                .claim("parentAgentId", parentAgentId)
                .claim("propertyId", propertyId)
                .claim("propertyName", propertyName)
                .claim("allowedActions", allowedActions)
                .claim("allowedModules", allowedModules)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + jwtExpiration))
                .signWith(getSigningKey(), SignatureAlgorithm.HS512)
                .compact();
    }

    public String generateRefreshToken(UserDetails userDetails) {
        Long userId = null;
        String subRole = null;
        if (userDetails instanceof User user) {
            userId = user.getId();
            subRole = user.getSubRole();
        }
        return Jwts.builder()
                .subject(userDetails.getUsername())
                .claim("userId", userId)
                .claim("subRole", subRole)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + refreshTokenExpiration))
                .signWith(getSigningKey(), SignatureAlgorithm.HS512)
                .compact();
    }

    public String extractUsername(String token) {
        try {
            return getAllClaimsFromToken(token).getPayload().getSubject();
        } catch (Exception e) {
            log.error("Error extracting username from token: {}", e.getMessage());
            return null;
        }
    }

    public boolean isTokenValid(String token) {
        try {
            Jwts.parser()
                    .verifyWith(getSigningKey())
                    .build()
                    .parseSignedClaims(token);
            return true;
        } catch (Exception e) {
            log.error("JWT validation error: {}", e.getMessage());
            return false;
        }
    }

    public boolean isTokenExpired(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            return claims.getExpiration().before(new Date());
        } catch (Exception e) {
            log.error("Error checking token expiration: {}", e.getMessage());
            return true;
        }
    }

    private Jws<Claims> getAllClaimsFromToken(String token) {
        return Jwts.parser()
                .verifyWith(getSigningKey())
                .build()
                .parseSignedClaims(token);
    }

    public long getTokenExpirationTime() {
        return jwtExpiration;
    }
}
