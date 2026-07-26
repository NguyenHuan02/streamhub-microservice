package com.ecomer.usermanagement.messaging;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserEvent {
    private Long userId;
    private String username;
    private String email;
    private String eventType;
    private String role;
    private Boolean isActive;
    private Long timestamp;
}
