package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.ApiEndpointPermission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ApiEndpointPermissionRepository extends JpaRepository<ApiEndpointPermission, Long> {
    List<ApiEndpointPermission> findAllByOrderByHttpMethodAscUrlPatternAsc();
    Optional<ApiEndpointPermission> findByHttpMethodIgnoreCaseAndUrlPattern(String httpMethod, String urlPattern);
}
