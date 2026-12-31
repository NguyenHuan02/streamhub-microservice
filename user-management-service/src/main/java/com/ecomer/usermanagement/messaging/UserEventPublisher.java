package com.ecomer.usermanagement.messaging;

import com.ecomer.usermanagement.entity.User;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Component
public class UserEventPublisher {

    private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger(UserEventPublisher.class);

    @Autowired
    private RabbitTemplate rabbitTemplate;

    private static final String USER_EXCHANGE = "user-exchange";
    private static final String USER_CREATED_ROUTING_KEY = "user.created";
    private static final String USER_DELETED_ROUTING_KEY = "user.deleted";
    private static final String USER_UPDATED_ROUTING_KEY = "user.updated";

    /**
     * Publishes a user created event to the RabbitMQ exchange.
     */
    public void publishUserCreatedEvent(User user) {
        publishEvent(user, "USER_CREATED", USER_CREATED_ROUTING_KEY);
    }

    /**
     * Publishes a user deleted event to the RabbitMQ exchange.
     */
    public void publishUserDeletedEvent(User user) {
        publishEvent(user, "USER_DELETED", USER_DELETED_ROUTING_KEY);
    }

    /**
     * Publishes a user updated event to the RabbitMQ exchange.
     */
    public void publishUserUpdatedEvent(User user) {
        publishEvent(user, "USER_UPDATED", USER_UPDATED_ROUTING_KEY);
    }

    /**
     * Chỉ bắn sự kiện RabbitMQ SAU KHI transaction DB đã commit thành công.
     * Nếu DB rollback do lỗi, event sẽ KHÔNG được gửi đi (tránh phantom event).
     */
    private void executeAfterCommit(Runnable action) {
        if (TransactionSynchronizationManager.isActualTransactionActive()
                && TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    action.run();
                }
            });
        } else {
            action.run();
        }
    }

    /**
     * Publishes a host onboarding request event to notify Admin.
     */
    public void publishHostRequestCreatedEvent(User user, String propertyName, String city) {
        final Long userId = user.getId();
        final String username = user.getUsername();
        final String ownerName = (user.getFirstName() != null ? user.getFirstName() : "") + " " + (user.getLastName() != null ? user.getLastName() : "");
        final String email = user.getEmail() != null ? user.getEmail() : "";
        final String propName = propertyName != null ? propertyName : (user.getPropertyName() != null ? user.getPropertyName() : "Cơ sở mới");
        final String cityVal = city != null ? city : "";

        executeAfterCommit(() -> {
            try {
                log.info("Publishing HOST_REQUEST_CREATED event for host user: {}", username);
                java.util.Map<String, Object> event = java.util.Map.of(
                    "eventType", "HOST_REQUEST_CREATED",
                    "userId", userId,
                    "username", username,
                    "ownerName", ownerName,
                    "email", email,
                    "propertyName", propName,
                    "city", cityVal,
                    "timestamp", System.currentTimeMillis()
                );
                rabbitTemplate.convertAndSend(USER_EXCHANGE, "notification.host.request", event);
                log.info("HOST_REQUEST_CREATED event published successfully.");
            } catch (Exception e) {
                log.error("Error publishing HOST_REQUEST_CREATED event: {}", e.getMessage());
            }
        });
    }

    /**
     * Unified helper method to construct and publish user events to avoid code duplication.
     */
    private void publishEvent(User user, String eventType, String routingKey) {
        final UserEvent event = UserEvent.builder()
                .userId(user.getId())
                .username(user.getUsername())
                .email(user.getEmail())
                .eventType(eventType)
                .role(user.getRole() != null ? user.getRole().name() : null)
                .isActive(user.getIsActive())
                .timestamp(System.currentTimeMillis())
                .build();
        final String username = user.getUsername();

        executeAfterCommit(() -> {
            try {
                log.info("Publishing event {} for user: {}", eventType, username);
                rabbitTemplate.convertAndSend(USER_EXCHANGE, routingKey, event);
                log.info("Event {} published successfully with routing key: {}", eventType, routingKey);
            } catch (Exception e) {
                log.error("Error publishing event {}: {}", eventType, e.getMessage(), e);
            }
        });
    }
}
