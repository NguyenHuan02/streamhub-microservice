package com.ecomer.productmanagement.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jws;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.List;

@Component
@Slf4j
public class JwtTokenProvider {

    @Value("${jwt.secret}")
    private String jwtSecret;

    private SecretKey getSigningKey() {
        return Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
    }

    public String extractUsername(String token) {
        try {
            return getAllClaimsFromToken(token).getPayload().getSubject();
        } catch (Exception e) {
            log.error("Error extracting username from token: {}", e.getMessage());
            return null;
        }
    }

    @SuppressWarnings("unchecked")
    public List<String> extractRoles(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            List<String> roles = claims.get("roles", List.class);
            return roles != null ? roles : Collections.emptyList();
        } catch (Exception e) {
            log.error("Error extracting roles from token: {}", e.getMessage());
            return Collections.emptyList();
        }
    }

    public String extractSubRole(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            return claims.get("subRole", String.class);
        } catch (Exception e) {
            return null;
        }
    }

    public String extractOwnerAgent(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            return claims.get("ownerAgent", String.class);
        } catch (Exception e) {
            return null;
        }
    }

    public String extractAllowedActions(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            return claims.get("allowedActions", String.class);
        } catch (Exception e) {
            return null;
        }
    }

    public Long extractUserId(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            Object val = claims.get("userId");
            if (val instanceof Number) return ((Number) val).longValue();
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    public Long extractParentAgentId(String token) {
        try {
            Claims claims = getAllClaimsFromToken(token).getPayload();
            Object val = claims.get("parentAgentId");
            if (val instanceof Number) return ((Number) val).longValue();
            return null;
        } catch (Exception e) {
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

    private Jws<Claims> getAllClaimsFromToken(String token) {
        return Jwts.parser()
                .verifyWith(getSigningKey())
                .build()
                .parseSignedClaims(token);
    }
}
