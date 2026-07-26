package com.ecomer.usermanagement.messaging;

import com.ecomer.usermanagement.entity.User;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

@Component
@Slf4j
public class UserEventPublisher {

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
     * Unified helper method to construct and publish user events to avoid code duplication.
     */
    private void publishEvent(User user, String eventType, String routingKey) {
        try {
            log.info("Publishing event {} for user: {}", eventType, user.getUsername());
            
            UserEvent event = UserEvent.builder()
                    .userId(user.getId())
                    .username(user.getUsername())
                    .email(user.getEmail())
                    .eventType(eventType)
                    .role(user.getRole() != null ? user.getRole().name() : null)
                    .isActive(user.getIsActive())
                    .timestamp(System.currentTimeMillis())
                    .build();

            rabbitTemplate.convertAndSend(USER_EXCHANGE, routingKey, event);
            log.info("Event {} published successfully with routing key: {}", eventType, routingKey);
        } catch (Exception e) {
            log.error("Error publishing event {}: {}", eventType, e.getMessage(), e);
        }
    }
}
