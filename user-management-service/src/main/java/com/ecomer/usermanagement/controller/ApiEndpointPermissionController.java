package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.AgentRoleConfigDTO;
import com.ecomer.usermanagement.dto.ApiEndpointPermissionDTO;
import com.ecomer.usermanagement.dto.PlatformRoleConfigDTO;
import com.ecomer.usermanagement.dto.RbacSnapshotDTO;
import com.ecomer.usermanagement.entity.ApiEndpointPermission;
import com.ecomer.usermanagement.exception.ResourceNotFoundException;
import com.ecomer.usermanagement.repository.AgentRoleConfigRepository;
import com.ecomer.usermanagement.repository.ApiEndpointPermissionRepository;
import com.ecomer.usermanagement.repository.PlatformRoleConfigRepository;
import com.ecomer.usermanagement.service.AgentRbacService;
import com.ecomer.usermanagement.service.RbacCacheSyncPublisher;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * DB-driven RBAC Endpoint Permission API:
 * - GET  /permissions/endpoint-map   -> Backward-compatible list of endpoint rules
 * - GET  /permissions/rbac-snapshot  -> Full live snapshot (endpoints + agentRoles + platformRoles + actionModuleMap)
 * - CRUD /permissions/endpoints      -> Manage endpoint rules dynamically in DB + push instant sync to Gateway
 * - POST /permissions/sync           -> Manually force-sync Gateway & downstream RBAC caches
 */
@RestController
@RequestMapping("/permissions")
@RequiredArgsConstructor
@Slf4j
public class ApiEndpointPermissionController {

    private final ApiEndpointPermissionRepository repository;
    private final AgentRoleConfigRepository agentRoleConfigRepository;
    private final PlatformRoleConfigRepository platformRoleConfigRepository;
    private final AgentRbacService agentRbacService;
    private final RbacCacheSyncPublisher syncPublisher;

    @GetMapping("/endpoint-map")
    @Transactional(readOnly = true)
    public ResponseEntity<List<ApiEndpointPermissionDTO>> getEndpointMap() {
        log.debug("Loading api_endpoint_permissions for gateway cache");
        List<ApiEndpointPermissionDTO> result = repository.findAllByOrderByHttpMethodAscUrlPatternAsc()
                .stream()
                .map(ApiEndpointPermissionDTO::fromEntity)
                .collect(Collectors.toList());
        return ResponseEntity.ok(result);
    }

    /**
     * Full live RBAC snapshot for API Gateway & downstream services.
     * Ensures 100% DB-driven real-time authorization with zero stale JWT permission issues.
     */
    @GetMapping("/rbac-snapshot")
    @Transactional(readOnly = true)
    public ResponseEntity<RbacSnapshotDTO> getRbacSnapshot() {
        List<ApiEndpointPermissionDTO> endpoints = repository.findAllByOrderByHttpMethodAscUrlPatternAsc()
                .stream()
                .map(ApiEndpointPermissionDTO::fromEntity)
                .collect(Collectors.toList());

        List<AgentRoleConfigDTO> agentRoles = agentRoleConfigRepository.findAll()
                .stream()
                .map(AgentRoleConfigDTO::fromEntity)
                .collect(Collectors.toList());

        List<PlatformRoleConfigDTO> platformRoles = platformRoleConfigRepository.findAllByOrderByIdAsc()
                .stream()
                .map(PlatformRoleConfigDTO::fromEntity)
                .collect(Collectors.toList());

        RbacSnapshotDTO snapshot = RbacSnapshotDTO.builder()
                .version(syncPublisher.getCurrentVersion())
                .endpoints(endpoints)
                .agentRoles(agentRoles)
                .platformRoles(platformRoles)
                .actionModuleMap(agentRbacService.getActionModuleMap())
                .build();

        return ResponseEntity.ok(snapshot);
    }

    @GetMapping("/endpoints")
    @Transactional(readOnly = true)
    public ResponseEntity<List<ApiEndpointPermissionDTO>> listEndpoints() {
        return getEndpointMap();
    }

    @PostMapping("/endpoints")
    @Transactional(rollbackFor = Throwable.class)
    public ResponseEntity<ApiEndpointPermissionDTO> createOrUpsertEndpoint(@RequestBody ApiEndpointPermissionDTO dto) {
        String method = dto.getHttpMethod() != null ? dto.getHttpMethod().trim().toUpperCase() : "GET";
        String pattern = normalizePattern(dto.getUrlPattern());
        String action = dto.getRequiredAction() != null ? dto.getRequiredAction().trim() : "AUTHENTICATED";

        ApiEndpointPermission entity = repository.findByHttpMethodIgnoreCaseAndUrlPattern(method, pattern)
                .orElse(ApiEndpointPermission.builder()
                        .httpMethod(method)
                        .urlPattern(pattern)
                        .build());

        entity.setHttpMethod(method);
        entity.setUrlPattern(pattern);
        entity.setRequiredAction(action);
        entity.setRequiredModule(dto.getRequiredModule());
        entity.setServiceName(dto.getServiceName() != null ? dto.getServiceName().trim() : "product-service");
        entity.setDescription(dto.getDescription());
        entity.setIsPublic(Boolean.TRUE.equals(dto.getIsPublic()));

        ApiEndpointPermission saved = repository.save(entity);
        syncPublisher.bumpVersionAndNotify("endpoint-saved:" + method + ":" + pattern);
        log.info("[RBAC] Saved endpoint rule: {} {} -> action={} module={} public={}",
                method, pattern, action, entity.getRequiredModule(), entity.getIsPublic());

        return ResponseEntity.status(HttpStatus.CREATED).body(ApiEndpointPermissionDTO.fromEntity(saved));
    }

    @PutMapping("/endpoints/{id}")
    @Transactional(rollbackFor = Throwable.class)
    public ResponseEntity<ApiEndpointPermissionDTO> updateEndpoint(
            @PathVariable Long id,
            @RequestBody ApiEndpointPermissionDTO dto) {
        ApiEndpointPermission entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Endpoint permission not found with id: " + id));

        if (dto.getHttpMethod() != null && !dto.getHttpMethod().isBlank()) {
            entity.setHttpMethod(dto.getHttpMethod().trim().toUpperCase());
        }
        if (dto.getUrlPattern() != null && !dto.getUrlPattern().isBlank()) {
            entity.setUrlPattern(normalizePattern(dto.getUrlPattern()));
        }
        if (dto.getRequiredAction() != null && !dto.getRequiredAction().isBlank()) {
            entity.setRequiredAction(dto.getRequiredAction().trim());
        }
        entity.setRequiredModule(dto.getRequiredModule());
        if (dto.getServiceName() != null) {
            entity.setServiceName(dto.getServiceName().trim());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getIsPublic() != null) {
            entity.setIsPublic(dto.getIsPublic());
        }

        ApiEndpointPermission saved = repository.save(entity);
        syncPublisher.bumpVersionAndNotify("endpoint-updated:" + saved.getHttpMethod() + ":" + saved.getUrlPattern());
        log.info("[RBAC] Updated endpoint rule id={}: {} {} -> {}",
                id, saved.getHttpMethod(), saved.getUrlPattern(), saved.getRequiredAction());

        return ResponseEntity.ok(ApiEndpointPermissionDTO.fromEntity(saved));
    }

    @DeleteMapping("/endpoints/{id}")
    @Transactional(rollbackFor = Throwable.class)
    public ResponseEntity<Void> deleteEndpoint(@PathVariable Long id) {
        ApiEndpointPermission entity = repository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Endpoint permission not found with id: " + id));
        repository.delete(entity);
        syncPublisher.bumpVersionAndNotify("endpoint-deleted:" + entity.getHttpMethod() + ":" + entity.getUrlPattern());
        log.info("[RBAC] Deleted endpoint rule id={}: {} {}", id, entity.getHttpMethod(), entity.getUrlPattern());
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/sync")
    public ResponseEntity<Map<String, Object>> forceSyncCaches() {
        long version = syncPublisher.bumpVersionAndNotify("manual-sync");
        return ResponseEntity.ok(Map.of(
                "status", "SYNC_TRIGGERED",
                "version", version
        ));
    }

    private String normalizePattern(String raw) {
        if (raw == null) return "/";
        String p = raw.trim();
        if (p.startsWith("/api/v1/")) {
            p = p.substring(7);
        } else if (p.equals("/api/v1")) {
            p = "/";
        }
        if (!p.startsWith("/")) {
            p = "/" + p;
        }
        if (p.endsWith("/") && p.length() > 1) {
            p = p.substring(0, p.length() - 1);
        }
        return p;
    }
}
