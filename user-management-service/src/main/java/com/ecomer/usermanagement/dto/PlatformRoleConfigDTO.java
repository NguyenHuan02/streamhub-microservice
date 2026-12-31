package com.ecomer.usermanagement.dto;

import com.ecomer.usermanagement.entity.PlatformRoleConfig;
import lombok.*;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PlatformRoleConfigDTO {

    private Long id;
    private String roleCode;
    private String roleName;
    private String category;
    private String scope;
    private String description;
    private String color;
    private String icon;
    private List<String> permissions;

    public static PlatformRoleConfigDTO fromEntity(PlatformRoleConfig entity) {
        if (entity == null) return null;
        List<String> perms = (entity.getPermissions() != null && !entity.getPermissions().isBlank())
                ? Arrays.stream(entity.getPermissions().split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .collect(Collectors.toList())
                : Collections.emptyList();

        return PlatformRoleConfigDTO.builder()
                .id(entity.getId())
                .roleCode(entity.getRoleCode())
                .roleName(entity.getRoleName())
                .category(entity.getCategory())
                .scope(entity.getScope())
                .description(entity.getDescription())
                .color(entity.getColor())
                .icon(entity.getIcon())
                .permissions(perms)
                .build();
    }
}
