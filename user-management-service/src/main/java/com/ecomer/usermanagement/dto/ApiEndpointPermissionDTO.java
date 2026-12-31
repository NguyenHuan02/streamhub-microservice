package com.ecomer.usermanagement.dto;

import com.ecomer.usermanagement.entity.ApiEndpointPermission;
import lombok.*;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ApiEndpointPermissionDTO {

    private Long id;
    private String httpMethod;
    private String urlPattern;
    private String requiredAction;
    private String requiredModule;
    private String serviceName;
    private Boolean isPublic;
    private String description;

    public static ApiEndpointPermissionDTO fromEntity(ApiEndpointPermission e) {
        return ApiEndpointPermissionDTO.builder()
                .id(e.getId())
                .httpMethod(e.getHttpMethod())
                .urlPattern(e.getUrlPattern())
                .requiredAction(e.getRequiredAction())
                .requiredModule(e.getRequiredModule())
                .serviceName(e.getServiceName())
                .isPublic(Boolean.TRUE.equals(e.getIsPublic()))
                .description(e.getDescription())
                .build();
    }
}
