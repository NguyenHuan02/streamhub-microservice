package com.ecomer.usermanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.OffsetDateTime;

@Entity
@Table(name = "api_endpoint_permissions", uniqueConstraints = {
        @UniqueConstraint(columnNames = {"http_method", "url_pattern"})
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ApiEndpointPermission {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "http_method", nullable = false, length = 10)
    private String httpMethod;

    @Column(name = "url_pattern", nullable = false, length = 255)
    private String urlPattern;

    @Column(name = "required_action", nullable = false, length = 255)
    private String requiredAction;

    @Column(name = "required_module", length = 64)
    private String requiredModule;

    @Column(name = "service_name", length = 64)
    @Builder.Default
    private String serviceName = "product-service";

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "is_public")
    @Builder.Default
    private Boolean isPublic = false;

    @Column(name = "created_at")
    private OffsetDateTime createdAt;

    @PrePersist
    public void prePersist() {
        if (createdAt == null) createdAt = OffsetDateTime.now();
    }
}
