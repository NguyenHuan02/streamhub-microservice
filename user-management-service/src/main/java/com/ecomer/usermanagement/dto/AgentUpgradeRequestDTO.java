package com.ecomer.usermanagement.dto;

import com.ecomer.usermanagement.entity.AgentUpgradeRequest;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AgentUpgradeRequestDTO {
    private Long id;
    private Long userId;
    private String username;
    private String email;
    private String fullName;
    private String channelName;
    private Long propertyId;
    private String propertyName;
    private String reason;
    private AgentUpgradeRequest.RequestStatus status;
    private String adminNote;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
