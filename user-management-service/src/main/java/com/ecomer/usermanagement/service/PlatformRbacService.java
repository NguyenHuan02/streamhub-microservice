package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.dto.PlatformRoleConfigDTO;
import com.ecomer.usermanagement.entity.PlatformRoleConfig;
import com.ecomer.usermanagement.repository.PlatformRoleConfigRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional(rollbackFor = Throwable.class)
public class PlatformRbacService {

    private final PlatformRoleConfigRepository repository;
    private final RbacCacheSyncPublisher syncPublisher;

    @Transactional(readOnly = true)
    public List<PlatformRoleConfigDTO> getAllRoles() {
        return repository.findAllByOrderByIdAsc()
                .stream()
                .map(PlatformRoleConfigDTO::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Optional<PlatformRoleConfig> findByRoleCode(String roleCode) {
        if (roleCode == null || roleCode.isBlank()) {
            return Optional.empty();
        }
        return repository.findByRoleCodeIgnoreCase(roleCode.trim());
    }

    public PlatformRoleConfigDTO saveOrUpdateRole(PlatformRoleConfigDTO dto) {
        String code = dto.getRoleCode().trim().toUpperCase();
        String permsJoined = (dto.getPermissions() != null)
                ? dto.getPermissions().stream().map(String::trim).filter(s -> !s.isEmpty()).collect(Collectors.joining(","))
                : "";

        PlatformRoleConfig entity = repository.findByRoleCodeIgnoreCase(code)
                .orElse(PlatformRoleConfig.builder().roleCode(code).build());

        entity.setRoleCode(code);
        entity.setRoleName(dto.getRoleName() != null ? dto.getRoleName() : code);
        entity.setCategory(dto.getCategory() != null ? dto.getCategory() : "PLATFORM");
        entity.setScope(dto.getScope() != null ? dto.getScope() : "ALL");
        entity.setDescription(dto.getDescription());
        entity.setColor(dto.getColor() != null ? dto.getColor() : "#fbbf24");
        entity.setIcon(dto.getIcon() != null ? dto.getIcon() : "fa-shield-halved");
        entity.setPermissions(permsJoined);

        PlatformRoleConfig saved = repository.save(entity);
        syncPublisher.bumpVersionAndNotify("platform-role-saved:" + code);
        log.info("Saved platform RBAC role [{}] with permissions: [{}]", code, permsJoined);
        return PlatformRoleConfigDTO.fromEntity(saved);
    }

    public void deleteRole(String roleCode) {
        if ("SUPER_ADMIN".equalsIgnoreCase(roleCode)) {
            throw new IllegalArgumentException("Không thể xóa vai trò SUPER_ADMIN");
        }
        repository.deleteByRoleCodeIgnoreCase(roleCode.trim());
        syncPublisher.bumpVersionAndNotify("platform-role-deleted:" + roleCode);
        log.info("Deleted platform RBAC role [{}]", roleCode);
    }
}
